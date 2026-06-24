package com.trustandpay.agentapp.service

import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.Debug
import android.util.Log
import android.provider.Settings
import androidx.annotation.RequiresApi
import com.scottyab.rootbeer.RootBeer
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.*
import java.io.File
import java.io.IOException
import java.net.InetSocketAddress
import java.net.Socket
import java.security.MessageDigest
import java.util.concurrent.TimeUnit

/**
 * Trust & Pay device-security constants.
 *
 * Mirrors the Customer App so the two apps gate on the same logic. Values are
 * specific to the Agent app (package + keystore).
 *
 * @author Sayedul Haque Sarker Sezan, email: sezansarker@gmail.com
 */
object SecurityConstants {
    /** Package-name repackaging check. */
    const val EXPECTED_PACKAGE_NAME = "com.trustandpay.agentapp"

    /**
     * Trusted release-certificate SHA-256 hashes (uppercase hex, no colons).
     * Two channels: the Play App Signing re-sign key + our own release keystore
     * (tap-agent-upload-keystore.jks).
     *
     * Empty => signature check fails-open (no enforcement, no brick). Fill both
     * before relying on tamper detection.
     */
    val EXPECTED_SIGNATURE_SHA256: Set<String> = setOf(
        // Play App Signing key cert (Play installs)
        "532873C1E8F3876B11F83F1E00ECC1CC5A44495652D1D3D9DE6F0F9C5C6EEE10",
        // Our own release keystore cert (Samsung + OEM stores)
        // keytool -list -v -keystore ./android/app/tap-agent-upload-keystore.jks -alias upload | grep SHA256
        "A7C85F00EBD4DE8E773F5B58CC0C4C01B9DBFFCE88904489C3A9E170A974890E"
    )

    /**
     * Installer-source enforcement. Disabled by default: we ship to Google Play,
     * Samsung Galaxy Store and Chinese OEM stores; enforcing causes false positives.
     */
    const val ENFORCE_INSTALLER_SOURCE = false

    val ALLOWED_INSTALLERS: Set<String> = setOf(
        "com.android.vending",              // Google Play
        "com.sec.android.app.samsungapps",  // Samsung Galaxy Store
        "com.huawei.appmarket",             // Huawei AppGallery
        "com.amazon.venezia",               // Amazon Appstore
    )
}

/**
 * SecurityUtilsService - Flutter plugin providing security & root status methods.
 *
 * It includes methods to detect:
 * * If the device is rooted,
 * * If it's running on an emulator,
 * * If USB debugging is enabled,
 * * If the app is running in debug mode,
 * * If a debugger is attached,
 * * If the app/package has been tampered (signature, package, installer),
 * * If a hooking framework (Frida / Xposed / Substrate) is present.
 *
 * @author Sayedul Haque Sarker Sezan, email: sezansarker@gmail.com
 */
class SecurityUtilsService : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware,
    CoroutineScope {

    companion object {
        private const val CHANNEL_NAME = "com.trustandpay.agentapp/security_utils"

        private val TAG = SecurityUtilsService::class.java.simpleName

        /** Hook-library substrings scanned in /proc/self/maps. */
        private val HOOK_LIBRARY_MARKERS = listOf(
            "frida", "gadget", "gum-js-loop", "linjector",
            "xposed", "edxposed", "lspatch", "lspd",
            "substrate", "cydia",
            "libriru", "zygisk"
        )

        /** Frida control server default ports. */
        private val FRIDA_DEFAULT_PORTS = intArrayOf(27042, 27043)

        /** Xposed / Substrate stack-trace package markers. */
        private val XPOSED_STACK_MARKERS = listOf(
            "de.robv.android.xposed",
            "com.saurik.substrate"
        )
    }

    private lateinit var channel: MethodChannel
    private var appContext: Context? = null
    private var activity: Activity? = null

    // --- CoroutineScope setup ---
    private val job = SupervisorJob()
    override val coroutineContext = Dispatchers.IO + job

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        appContext = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, CHANNEL_NAME)
        channel.setMethodCallHandler(this)

        Log.d(TAG, "onAttachedToEngine: $appContext")
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        job.cancel() // cancel all background work
    }

    @RequiresApi(Build.VERSION_CODES.O)
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val ctx = appContext ?: run {
            result.error("NO_CONTEXT", "Context not available", null)
            return
        }

        Log.d(TAG, "onMethodCall: ${call.method}")

        when (call.method) {
            "isRooted" -> launchSafe(result) { result.success(isDeviceRooted(ctx)) }
            "isRootedDetailed" -> launchSafe(result) { result.success(getRootStatus(ctx, true)) }
            "isAdbEnabled" -> launchSafe(result) { result.success(isAdbEnabled(ctx)) }
            "isDebugBuild" -> launchSafe(result) { result.success(isDebugBuild(ctx)) }
            "isEmulator" -> launchSafe(result) { result.success(isEmulator()) }
            "isDebuggerAttached" -> launchSafe(result) { result.success(isDebuggerActive(ctx)) }
            "isTampered" -> launchSafe(result) { result.success(isTampered(ctx)) }
            "isHooked" -> launchSafe(result) { result.success(isHookingDetected()) }
            "evaluateSecurity" -> launchSafe(result) { result.success(evaluateSecurity(ctx)) }
            "openDeveloperSettings" -> {
                result.success(openDeveloperSettings(ctx))
            }

            else -> result.notImplemented()
        }
    }

    /**
     * Launches a coroutine and handles exceptions by returning an error to Flutter.
     *
     * @param result The MethodChannel.Result to send the result back to Flutter.
     * @param block The suspend function to execute within the coroutine.
     * */
    private fun launchSafe(result: MethodChannel.Result, block: suspend CoroutineScope.() -> Unit) {
        launch {
            try {
                block()
            } catch (e: Exception) {
                withContext(Dispatchers.Main) {
                    result.error("SECURITY_UTILS_ERROR", e.message, null)
                }
            }
        }
    }

    /**
     * Aggregate evaluation: runs every detector and returns a flat flag map in a
     * single round trip. Each detector is wrapped so a failure never throws — a
     * detector that errors reports false (fail-safe).
     *
     * @param context: [Context]
     * @return [Map] of detection flags.
     */
    private fun evaluateSecurity(context: Context): Map<String, Any> = mapOf(
        "isRooted" to safeCheck("root") { isDeviceRooted(context) },
        "isEmulator" to safeCheck("emulator") { isEmulator() },
        "isDebugBuild" to safeCheck("debugBuild") { isDebugBuild(context) },
        "isDebuggerAttached" to safeCheck("debugger") { isDebuggerActive(context) },
        "isAdbEnabled" to safeCheck("adb") { isAdbEnabled(context) },
        "isTampered" to safeCheck("tamper") { isTampered(context) },
        "isHooked" to safeCheck("hook") { isHookingDetected() },
        "sdkInt" to Build.VERSION.SDK_INT
    )

    /**
     * Runs a detector defensively. Any throwable is swallowed and reported as
     * false so one failing check never breaks the aggregate.
     */
    private inline fun safeCheck(name: String, block: () -> Boolean): Boolean = try {
        block()
    } catch (e: Throwable) {
        Log.w(TAG, "detection '$name' failed: ${e.javaClass.simpleName}")
        false
    }

    /**
     * Check if device is rooted (multiple techniques)
     *
     * @param context: [Context]
     * @return [Boolean]
     */
    private fun isDeviceRooted(context: Context): Boolean =
        (checkSuExists() || checkSuCommand() || checkWithRootBeer(context))

    private val suPaths = listOf(
        "/system/bin/su", "/system/xbin/su", "/sbin/su", "/system/sd/xbin/su",
        "/system/bin/failsafe/su", "/data/local/xbin/su", "/data/local/bin/su",
        "/data/local/su", "/su/bin/su"
    )

    /**
     * Check for common SU (Superuser) binary locations
     *
     * @return [Boolean]
     * */
    private fun checkSuExists(): Boolean = suPaths.any { File(it).exists() }

    /**
     * Check if 'su' command can be executed
     * This method attempts to execute the 'su' command to see if the device is rooted.
     * If the command is successful, the device is considered rooted.
     *
     * Note: This method may not work on all devices due to security restrictions.
     *
     * @return [Boolean]
     * */
    private fun checkSuCommand(): Boolean {
        return try {
            val process = ProcessBuilder("su", "-c", "id").redirectErrorStream(true).start()
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                if (!process.waitFor(1500, TimeUnit.MILLISECONDS)) {
                    process.destroy(); return false
                }
            } else {
                process.waitFor()
            }
            process.exitValue() == 0
        } catch (_: IOException) {
            false
        } catch (_: SecurityException) {
            false
        } catch (_: Exception) {
            false
        }
    }

    /**
     * Check for root using RootBeer library
     *
     * @param context: [Context]
     * @return [Boolean]
     * */
    private fun checkWithRootBeer(context: Context): Boolean = try {
        RootBeer(context).isRooted
    } catch (_: Throwable) {
        false
    }

    /**
     * Check if running on Emulator
     *
     * @return [Boolean]
     */
    private fun isEmulator(): Boolean = (Build.FINGERPRINT.startsWith("generic")
            || Build.MODEL.contains("Emulator")
            || Build.MODEL.contains("Android SDK built for x86")
            || Build.MANUFACTURER.contains("Genymotion")
            || (Build.BRAND.startsWith("generic") && Build.DEVICE.startsWith("generic"))
            || Build.PRODUCT == "google_sdk")

    /**
     * Get root status
     *
     * If detailed is true, return a map with detailed information
     *
     * @param context: [Context]
     * @param detailed: [Boolean]
     *
     * @return [Map]
     *
     * @see [checkSuExists]
     * @see [checkSuCommand]
     * @see [checkWithRootBeer]
     * @see [isEmulator]
     * */
    private fun getRootStatus(context: Context, detailed: Boolean): Map<String, Any> {
        val suExists = checkSuExists()
        val suCommand = checkSuCommand()
        val rootBeer = checkWithRootBeer(context)
        val emulator = isEmulator()
        val rooted = (suExists || suCommand || rootBeer) && !emulator
        return if (detailed) mapOf(
            "isRooted" to rooted,
            "suExists" to suExists,
            "suCommand" to suCommand,
            "rootBeer" to rootBeer,
            "isEmulator" to emulator,
            "sdkInt" to Build.VERSION.SDK_INT
        ) else mapOf("isRooted" to rooted)
    }

    /**
     * Check if ADB (USB debugging) is enabled
     *
     * @param context: [Context]
     * @return [Boolean]
     */
    private fun isAdbEnabled(context: Context): Boolean = try {
        val adbEnabled = Settings.Global.getInt(
            context.contentResolver, Settings.Global.ADB_ENABLED, 0
        ) == 1
        val devOptionsEnabled = Settings.Global.getInt(
            context.contentResolver, Settings.Global.DEVELOPMENT_SETTINGS_ENABLED, 0
        ) == 1
        // Only treat ADB as a recoverable gate when the toggle is actually reachable.
        // On some Chinese OEMs ADB_ENABLED stays 1 (stale) while Developer Options is
        // off — USB debugging isn't functional and the settings intent dead-ends, so
        // gating here would trap the user with no way out.
        adbEnabled && devOptionsEnabled
    } catch (_: Exception) {
        false
    }

    /**
     * Check if app is in Debug mode (the APK is flagged debuggable)
     *
     * @param context: [Context]
     * @return [Boolean]
     */
    private fun isDebugBuild(context: Context): Boolean =
        (context.applicationInfo.flags and android.content.pm.ApplicationInfo.FLAG_DEBUGGABLE) != 0

    /**
     * Check if a debugger is actively attached (distinct from a debuggable build).
     * Combines a live JDWP connection, a process waiting for a debugger, and the
     * debuggable build flag.
     *
     * @param context: [Context]
     * @return [Boolean]
     */
    private fun isDebuggerActive(context: Context): Boolean = try {
        Debug.isDebuggerConnected() || Debug.waitingForDebugger() || isDebugBuild(context)
    } catch (_: Throwable) {
        false
    }

    // region Tamper / repackaging ------------------------------------------------

    /**
     * Aggregate tamper check: signature mismatch OR package mismatch OR (when
     * enabled) an untrusted installer source.
     *
     * @param context: [Context]
     * @return [Boolean]
     */
    private fun isTampered(context: Context): Boolean {
        val signatureMismatch = isSignatureMismatch(context)
        val packageMismatch = context.packageName != SecurityConstants.EXPECTED_PACKAGE_NAME
        val installerUntrusted =
            SecurityConstants.ENFORCE_INSTALLER_SOURCE && isInstallerUntrusted(context)
        return signatureMismatch || packageMismatch || installerUntrusted
    }

    /**
     * True only when we can read at least one signing cert AND none of them match
     * a trusted hash. Fails open when no expected hashes are configured or the
     * signing certs cannot be read, so a misconfiguration never bricks the app.
     */
    private fun isSignatureMismatch(context: Context): Boolean {
        val expected = SecurityConstants.EXPECTED_SIGNATURE_SHA256
            .filter { it.isNotBlank() }
            .map { it.uppercase() }
            .toSet()
        if (expected.isEmpty()) return false       // unset -> don't enforce
        val hashes = getSignatureHashes(context)
        if (hashes.isEmpty()) return false          // unreadable -> fail-open
        return hashes.none { it.uppercase() in expected }
    }

    @Suppress("DEPRECATION", "PackageManagerGetSignatures")
    private fun getSignatureHashes(context: Context): List<String> {
        return try {
            val pm = context.packageManager
            val pkg = context.packageName
            val signatures = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                val info = pm.getPackageInfo(pkg, PackageManager.GET_SIGNING_CERTIFICATES)
                val signingInfo = info.signingInfo
                when {
                    signingInfo == null -> emptyArray()
                    signingInfo.hasMultipleSigners() -> signingInfo.apkContentsSigners
                    else -> signingInfo.signingCertificateHistory
                }
            } else {
                pm.getPackageInfo(pkg, PackageManager.GET_SIGNATURES).signatures
            }
            signatures.orEmpty().map { sig ->
                val digest = MessageDigest.getInstance("SHA-256").digest(sig.toByteArray())
                digest.joinToString("") { "%02X".format(it) }
            }
        } catch (e: Throwable) {
            Log.w(TAG, "signature read failed: ${e.javaClass.simpleName}")
            emptyList()
        }
    }

    private fun isInstallerUntrusted(context: Context): Boolean {
        return try {
            val pm = context.packageManager
            val installer = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                pm.getInstallSourceInfo(context.packageName).installingPackageName
            } else {
                @Suppress("DEPRECATION")
                pm.getInstallerPackageName(context.packageName)
            }
            installer == null || installer !in SecurityConstants.ALLOWED_INSTALLERS
        } catch (e: Throwable) {
            Log.w(TAG, "installer read failed: ${e.javaClass.simpleName}")
            false
        }
    }

    // endregion

    /**
     * Opens the system Developer Options screen so the user can turn off USB
     * debugging (RECOVERABLE flow). Falls back to the app details settings.
     *
     * @param context: [Context]
     * @return [Boolean] true if an activity was launched.
     */
    private fun openDeveloperSettings(context: Context): Boolean {
        val intents = listOf(
            android.content.Intent(Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS),
            android.content.Intent(Settings.ACTION_SETTINGS)
        )
        for (intent in intents) {
            try {
                val target = activity ?: context
                if (target !is Activity) {
                    intent.addFlags(android.content.Intent.FLAG_ACTIVITY_NEW_TASK)
                }
                target.startActivity(intent)
                return true
            } catch (_: Throwable) {
                // try next fallback
            }
        }
        return false
    }

    // region Hooking frameworks (Frida / Xposed / Substrate) ---------------------

    /**
     * Aggregate hooking-framework detection across five independent signals.
     *
     * @return [Boolean]
     */
    private fun isHookingDetected(): Boolean =
        checkHookLibrariesInMaps() ||
                checkFridaPorts() ||
                checkFridaArtifacts() ||
                checkXposedOnStack() ||
                checkXposedClassesLoaded()

    private fun checkHookLibrariesInMaps(): Boolean = try {
        File("/proc/self/maps").bufferedReader().useLines { lines ->
            lines.any { line ->
                val lower = line.lowercase()
                HOOK_LIBRARY_MARKERS.any { marker -> lower.contains(marker) }
            }
        }
    } catch (_: Throwable) {
        false
    }

    private fun checkFridaPorts(): Boolean {
        for (port in FRIDA_DEFAULT_PORTS) {
            try {
                Socket().use { socket ->
                    socket.connect(InetSocketAddress("127.0.0.1", port), 120)
                    return true
                }
            } catch (_: Throwable) {
                // connection refused / timeout — port not open, keep probing.
            }
        }
        return false
    }

    private fun checkFridaArtifacts(): Boolean = try {
        val candidates = listOf(
            "/data/local/tmp/re.frida.server",
            "/data/local/tmp/frida-server"
        )
        if (candidates.any { File(it).exists() }) {
            true
        } else {
            File("/proc/self/fd").listFiles()?.any { fd ->
                try {
                    fd.canonicalPath.lowercase().contains("frida")
                } catch (_: Throwable) {
                    false
                }
            } ?: false
        }
    } catch (_: Throwable) {
        false
    }

    private fun checkXposedOnStack(): Boolean = try {
        Throwable().stackTrace.any { element ->
            val name = element.className
            XPOSED_STACK_MARKERS.any { marker -> name.startsWith(marker) }
        }
    } catch (_: Throwable) {
        false
    }

    private fun checkXposedClassesLoaded(): Boolean {
        val classNames = listOf(
            "de.robv.android.xposed.XposedBridge",
            "de.robv.android.xposed.XposedHelpers"
        )
        return classNames.any { className ->
            try {
                Class.forName(className)
                true
            } catch (_: Throwable) {
                false
            }
        }
    }

    // endregion

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
        Log.d(TAG, "Activity detached — canceling any active jobs")
        job.cancelChildren()
    }
}

package com.trustandpay.agentapp.service

import android.accessibilityservice.AccessibilityServiceInfo
import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.Debug
import android.util.Log
import android.provider.Settings
import android.view.accessibility.AccessibilityManager
import androidx.annotation.RequiresApi
import com.scottyab.rootbeer.RootBeer
import com.trustandpay.agentapp.security.RiskSignalStore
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
     * Installer allowlist — soft signal only (never gates). We ship to Google Play,
     * Samsung Galaxy Store and Chinese OEM stores; the installer id cannot distinguish
     * a repackaged app from a legitimate OEM-store / migrated / restored install, so it
     * is published to [RiskSignalStore] for backend risk scoring instead of enforcing.
     * Mirrors the Customer App's 12-entry list.
     */
    val ALLOWED_INSTALLERS: Set<String> = setOf(
        "com.android.vending",              // Google Play
        "com.amazon.venezia",               // Amazon Appstore
        "com.sec.android.app.samsungapps",  // Samsung Galaxy Store
        "com.huawei.appmarket",             // Huawei AppGallery
        "com.xiaomi.market",                // Xiaomi GetApps
        "com.xiaomi.mipicks",               // Xiaomi Market (global)
        "com.bbk.appstore",                 // Vivo App Store (CN)
        "com.vivo.appstore",                // Vivo App Store (global)
        "com.oppo.market",                  // OPPO App Market
        "com.heytap.market",                // OPPO/HeyTap Market
        "com.hihonor.appmarket",            // Honor App Market
        "com.transsnet.store",              // Transsion Palm Store
    )

    /**
     * Accessibility services that are never flagged: screen readers, password-manager
     * autofill, OEM accessibility suites. Identity is the OWNING package. Mirrors the
     * Customer App's list verbatim.
     */
    val A11Y_ALLOWLIST: Set<String> = setOf(
        "com.google.android.marvin.talkback",         // Google TalkBack
        "com.samsung.android.accessibility.talkback", // Samsung TalkBack
        "com.samsung.accessibility",                  // Samsung accessibility suite
        "com.lastpass.lpandroid",                     // LastPass autofill
        "com.x8bit.bitwarden",                        // Bitwarden autofill
        "com.agilebits.onepassword",                  // 1Password autofill
        "com.microsoft.appmanager",                   // Phone Link
    )

    /**
     * Known-malicious accessibility packages — the ONLY set that gates (RECOVERABLE).
     * Intentionally empty until backed by threat intel; extend as intel lands.
     * Mirrors the Customer App's placeholder.
     */
    val A11Y_BLACKLIST: Set<String> = setOf()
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

        /** Known Xposed / LSPosed manager packages (installed-app probe). */
        private val XPOSED_INSTALLER_PACKAGES = listOf(
            "de.robv.android.xposed.installer",
            "org.meowcat.edxposed.manager",
            "io.va.exposed",
            "org.lsposed.manager"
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
            "isHooked" -> launchSafe(result) { result.success(isHookingDetected(ctx)) }
            "evaluateSecurity" -> launchSafe(result) { result.success(evaluateSecurity(ctx)) }
            "openDeveloperSettings" -> {
                result.success(openDeveloperSettings(ctx))
            }

            "openAccessibilitySettings" -> {
                result.success(openAccessibilitySettings(ctx))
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
     * single round trip. Each detector is wrapped by [safeCheck]: a failed detection
     * is logged and treated as "not detected" so one throwing check never breaks the
     * aggregate (mirrors the Customer App's `SecurityUtils.evaluate`).
     *
     * Also publishes the installer-source soft signal into [RiskSignalStore] so it
     * rides the X-Risk-Signals header. The accessibility scan is kept dormant to match
     * the Customer App (see the commented block below).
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
        "isHooked" to safeCheck("hook") { isHookingDetected(context) },
        // Accessibility-abuse — GRADED, never a blanket block. Kept dormant to match the
        // Customer App, where the accessibility block in `SecurityUtils.evaluate()` is
        // commented out (staged rollout, pending threat intel). The scan, the A11Y_*
        // tables and the gate's accessibility tile all remain in place but are not
        // invoked, so `updateAccessibility` is never called (a11y header arrays stay
        // empty) and no accessibility gate fires. Re-enable by restoring the block below.
//        "isAccessibilityAbuse" to safeCheck("accessibility") {
//            val scan = scanAccessibilityServices(context)
//            // Always published (even when clean) — unknown services are a soft
//            // backend signal; ONLY blacklist hits gate (RECOVERABLE).
//            RiskSignalStore.updateAccessibility(scan.blacklisted, scan.unknown)
//            scan.blacklisted.isNotEmpty()
//        },
        "isAccessibilityAbuse" to false,
        "sdkInt" to Build.VERSION.SDK_INT
    ).also {
        safeCheck("installer") {
            val installer = getInstallerPackage(context)
            RiskSignalStore.updateInstaller(
                installer,
                installer != null && installer in SecurityConstants.ALLOWED_INSTALLERS
            )
            false // soft signal only — never contributes a gate flag
        }
    }

    /**
     * Runs a single detection defensively. A failed detection attempt is logged (not fatal)
     * and treated as "not detected" so a throwing check never crashes the app nor blocks a
     * legitimate user. Mirrors the Customer App's `SecurityUtils.safeCheck`.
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
     * Check for root using the RootBeer library.
     *
     * Deliberately does NOT use the blanket `rootBeer.isRooted`: that aggregate includes
     * `detectTestKeys()` (some stock Chinese-OEM ROMs ship `test-keys` build tags) and
     * `checkForRWPaths()` (nonstandard rw mounts on some OEM firmwares) — both known
     * false-positive sources on unrooted devices. We run the individual checks that
     * actually indicate root tooling and skip those two. Mirrors the Customer App.
     *
     * @param context: [Context]
     * @return [Boolean]
     * */
    private fun checkWithRootBeer(context: Context): Boolean = try {
        val rootBeer = RootBeer(context)
        rootBeer.detectRootManagementApps() ||
                rootBeer.detectPotentiallyDangerousApps() ||
                rootBeer.checkForSuBinary() ||
                rootBeer.checkForMagiskBinary() ||
                rootBeer.checkForDangerousProps() ||
                rootBeer.checkSuExists() ||
                rootBeer.checkForRootNative()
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
     * Aggregate tamper check: signature mismatch OR package mismatch.
     *
     * Installer source is deliberately NOT part of this check — it cannot distinguish
     * a repackaged app from a legitimate OEM-store / migrated / restored install, so it
     * is published to [RiskSignalStore] as a soft signal instead (see [evaluateSecurity]).
     * Mirrors the Customer App.
     *
     * @param context: [Context]
     * @return [Boolean]
     */
    private fun isTampered(context: Context): Boolean {
        val signatureMismatch = isSignatureMismatch(context)
        val packageMismatch = context.packageName != SecurityConstants.EXPECTED_PACKAGE_NAME
        return signatureMismatch || packageMismatch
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

    /**
     * @return the package name of whatever installed this app, or null when unknown
     * (sideload, `adb install`, some phone-clone/restore paths, or a failed read).
     * Feeds the installer soft signal only — see [evaluateSecurity] and
     * [SecurityConstants.ALLOWED_INSTALLERS].
     */
    private fun getInstallerPackage(context: Context): String? {
        return try {
            val pm = context.packageManager
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                pm.getInstallSourceInfo(context.packageName).installingPackageName
            } else {
                @Suppress("DEPRECATION")
                pm.getInstallerPackageName(context.packageName)
            }
        } catch (e: Throwable) {
            Log.w(TAG, "installer read failed: ${e.javaClass.simpleName}")
            null
        }
    }

    // endregion

    // region Accessibility-abuse detection (graded allowlist / blacklist / unknown) ----

    /**
     * Result of one accessibility-services scan, already partitioned by our policy.
     *
     * @property blacklisted enabled services on [SecurityConstants.A11Y_BLACKLIST] —
     *   these drive a RECOVERABLE gate.
     * @property unknown enabled services that are neither allowlisted nor blacklisted —
     *   a soft risk signal only (surfaced to the backend), never a block.
     *
     * (Allowlisted services aren't carried here — they're dropped entirely.)
     */
    data class AccessibilityScan(
        val blacklisted: List<String>,
        val unknown: List<String>
    )

    /**
     * Enumerate the currently-enabled accessibility services and classify each by
     * package id. Mirrors the Customer App's graded policy: allowlist → dropped,
     * blacklist → gates (RECOVERABLE), anything else → soft backend signal.
     *
     * Defensive: any failure yields an empty scan (treated as "nothing detected") so a
     * throwing probe never crashes the app nor traps a legitimate user — same as the
     * Customer App's `scanAccessibilityServices`.
     *
     * @param context: [Context]
     * @return [AccessibilityScan]
     */
    private fun scanAccessibilityServices(context: Context): AccessibilityScan {
        return try {
            val am = context.getSystemService(Context.ACCESSIBILITY_SERVICE) as? AccessibilityManager
                ?: return AccessibilityScan(emptyList(), emptyList())
            val enabled =
                am.getEnabledAccessibilityServiceList(AccessibilityServiceInfo.FEEDBACK_ALL_MASK)

            // A service's identity is its OWNING package, not the service class. Our
            // own app is never a threat to itself, so drop it.
            val packages = enabled.orEmpty()
                .mapNotNull { it.resolveInfo?.serviceInfo?.packageName }
                .filter { it != context.packageName }
                .distinct()

            AccessibilityScan(
                blacklisted = packages.filter { it in SecurityConstants.A11Y_BLACKLIST },
                unknown = packages.filter {
                    it !in SecurityConstants.A11Y_ALLOWLIST && it !in SecurityConstants.A11Y_BLACKLIST
                }
            )
        } catch (e: Throwable) {
            Log.w(TAG, "accessibility scan failed: ${e.javaClass.simpleName}")
            AccessibilityScan(emptyList(), emptyList())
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

    /**
     * Opens the system Accessibility settings so the user can disable a flagged
     * service (RECOVERABLE flow). Falls back to the generic settings screen.
     *
     * @param context: [Context]
     * @return [Boolean] true if an activity was launched.
     */
    private fun openAccessibilitySettings(context: Context): Boolean {
        val intents = listOf(
            android.content.Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS),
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
     * Aggregate hooking-framework detection across six independent signals.
     *
     * @param context: [Context]
     * @return [Boolean]
     */
    private fun isHookingDetected(context: Context): Boolean =
        checkHookLibrariesInMaps() ||
                checkFridaPorts() ||
                checkFridaArtifacts() ||
                checkXposedOnStack() ||
                checkXposedClassesLoaded() ||
                checkXposedInstallerPackages(context)

    /** @return true when any known Xposed / LSPosed manager package is installed. */
    private fun checkXposedInstallerPackages(context: Context): Boolean =
        XPOSED_INSTALLER_PACKAGES.any { pkg ->
            try {
                context.packageManager.getPackageInfo(pkg, 0)
                true
            } catch (_: Throwable) {
                false
            }
        }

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

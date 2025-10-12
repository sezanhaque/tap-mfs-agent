package com.trustandpay.agentapp.service

import android.app.Activity
import android.content.Context
import android.os.Build
import android.os.Handler
import android.os.Looper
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
import java.util.concurrent.TimeUnit

/**
 * SecurityUtilsService - Flutter plugin providing security & root status methods.
 *
 * It includes methods to detect:
 * * If the device is rooted,
 * * If it's running on an emulator,
 * * If USB debugging is enabled
 * * If the app is running in debug mode.
 *
 * @author Sayedul Haque Sarker Sezan, email: sezansarker@gmail.com
 */
class SecurityUtilsService : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware,
    CoroutineScope {

    companion object {
        private const val CHANNEL_NAME = "com.trustandpay.agentapp/security_utils"

        private val TAG = SecurityUtilsService::class.java.simpleName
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
        Settings.Global.getInt(context.contentResolver, Settings.Global.ADB_ENABLED, 0) == 1
    } catch (_: Exception) {
        false
    }

    /**
     * Check if app is in Debug mode
     *
     * @param context: [Context]
     * @return [Boolean]
     */
    private fun isDebugBuild(context: Context): Boolean =
        (context.applicationInfo.flags and android.content.pm.ApplicationInfo.FLAG_DEBUGGABLE) != 0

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


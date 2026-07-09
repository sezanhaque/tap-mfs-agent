package com.trustandpay.agentapp.service

import android.app.Activity
import android.util.Log
import com.trustandpay.agentapp.security.SensitiveScreenGuard
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * ScreenGuardService — Flutter plugin that drives [SensitiveScreenGuard] off GetX routing.
 *
 * Dart calls `setSensitive(true)` when a sensitive route (auth / PIN) is entered and
 * `setSensitive(false)` when it is left. This applies/clears FLAG_SECURE, touch filtering
 * and (API 31+) overlay hiding on the current activity — the Flutter analog of the Customer
 * App wiring the guard from `BaseActivity` / `BasePinFragment`.
 *
 * [isSensitiveActive] is read by [com.trustandpay.agentapp.MainActivity.dispatchTouchEvent]
 * to reject obscured touches only while a sensitive screen is up.
 *
 * @author Sayedul Haque Sarker Sezan, email: sezansarker@gmail.com
 */
class ScreenGuardService : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware {

    companion object {
        private const val CHANNEL_NAME = "com.trustandpay.agentapp/screen_guard"

        private val TAG = ScreenGuardService::class.java.simpleName

        /** True while a sensitive screen is foregrounded — gates obscured-touch rejection. */
        @Volatile
        var isSensitiveActive: Boolean = false
            private set
    }

    private lateinit var channel: MethodChannel
    private var activity: Activity? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, CHANNEL_NAME)
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "setSensitive" -> {
                val active = call.arguments as? Boolean ?: false
                result.success(setSensitive(active))
            }

            else -> result.notImplemented()
        }
    }

    /**
     * Apply or clear the sensitive-screen guard on the current activity. Runs on the platform
     * main thread (MethodChannel handlers do), which is required for window-flag changes.
     *
     * @return true when applied to a live activity; false when no activity is attached.
     */
    private fun setSensitive(active: Boolean): Boolean {
        isSensitiveActive = active
        val a = activity ?: run {
            Log.w(TAG, "setSensitive($active) with no attached activity")
            return false
        }
        if (active) {
            SensitiveScreenGuard.applyFlagSecure(a)
            SensitiveScreenGuard.applyTouchFiltering(a.window.decorView)
            SensitiveScreenGuard.onScreenForeground(a)
        } else {
            SensitiveScreenGuard.clearFlagSecure(a)
            try {
                a.window.decorView.filterTouchesWhenObscured = false
            } catch (e: Exception) {
                Log.w(TAG, "clear touch filtering failed: ${e.javaClass.simpleName}")
            }
            SensitiveScreenGuard.onScreenBackground(a)
        }
        return true
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        // Re-assert on a fresh activity instance so the guard survives recreation
        // (e.g. "Don't keep activities", rotation) while a sensitive route is active.
        if (isSensitiveActive) setSensitive(true)
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
        if (isSensitiveActive) setSensitive(true)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onDetachedFromActivity() {
        activity = null
    }
}

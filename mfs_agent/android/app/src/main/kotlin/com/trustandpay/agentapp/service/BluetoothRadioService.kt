package com.trustandpay.agentapp.service

import android.app.Activity
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothManager
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.provider.Settings
import android.util.Log
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * BluetoothRadioService — Flutter plugin that lets the printer picker switch the Bluetooth radio
 * on without leaving the app.
 *
 * `requestEnable` fires [BluetoothAdapter.ACTION_REQUEST_ENABLE], which Android renders as a
 * system dialog over the current screen ("An app wants to turn on Bluetooth"). The agent stays in
 * the printer sheet, so the paired-device list can simply reload once the answer comes back.
 * `openSettings` is the fallback — and the route for pairing a *new* printer, which the app never
 * does itself because it reads the OS bonded list rather than scanning.
 *
 * Both intents need an activity, hence [ActivityAware]. `ACTION_REQUEST_ENABLE` additionally needs
 * BLUETOOTH_CONNECT on Android 12+; Dart requests it before calling in.
 *
 * @author Sayedul Haque Sarker Sezan, email: sezansarker@gmail.com
 */
class BluetoothRadioService : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware {

    companion object {
        private const val CHANNEL_NAME = "com.trustandpay.agentapp/bluetooth_radio"

        /** Activity result code for the enable-Bluetooth dialog. SmsConsentService owns 10020/10021. */
        private const val REQUEST_ENABLE_BLUETOOTH = 10030

        private val TAG = BluetoothRadioService::class.java.simpleName
    }

    private lateinit var channel: MethodChannel
    private var context: Context? = null
    private var activity: Activity? = null

    /** The `requestEnable` call waiting on the system dialog, or null when none is in flight. */
    private var pendingResult: MethodChannel.Result? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, CHANNEL_NAME)
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        context = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "requestEnable" -> requestEnable(result)

            "openSettings" -> {
                openSettings()
                result.success(null)
            }

            else -> result.notImplemented()
        }
    }

    /**
     * Ask the user to switch the radio on via the system dialog.
     *
     * Answers immediately (without a dialog) when there is nothing to ask: no adapter, the radio
     * is already on, no attached activity, or the intent cannot be launched. `false` in those
     * cases tells Dart to fall back to [openSettings]; the real answer otherwise arrives through
     * the activity result.
     */
    private fun requestEnable(result: MethodChannel.Result) {
        val adapter = bluetoothAdapter()
        if (adapter == null) {
            Log.w(TAG, "requestEnable with no bluetooth adapter on this device")
            result.success(false)
            return
        }

        if (isRadioOn(adapter)) {
            result.success(true)
            return
        }

        val a = activity ?: run {
            Log.w(TAG, "requestEnable with no attached activity")
            result.success(false)
            return
        }

        // A second dialog cannot be shown over the first: settle the older call so its Dart future
        // never hangs, and let the new one own the dialog that is about to open.
        pendingResult?.let {
            Log.w(TAG, "requestEnable called while one was already pending")
            it.success(false)
        }
        pendingResult = result

        try {
            a.startActivityForResult(
                Intent(BluetoothAdapter.ACTION_REQUEST_ENABLE),
                REQUEST_ENABLE_BLUETOOTH
            )
        } catch (e: Exception) {
            // ActivityNotFoundException: no handler for the intent (rare, but some stripped ROMs).
            // SecurityException: BLUETOOTH_CONNECT missing on Android 12+.
            Log.e(TAG, "Could not start the enable-bluetooth dialog", e)
            pendingResult = null
            result.success(false)
        }
    }

    /**
     * Open the system Bluetooth screen, where the radio can be toggled and new printers paired.
     * Falls back to the top-level Settings screen if the Bluetooth one is unreachable.
     */
    private fun openSettings() {
        if (!startSettings(Settings.ACTION_BLUETOOTH_SETTINGS)) {
            startSettings(Settings.ACTION_SETTINGS)
        }
    }

    /** Launch [action] from the attached activity, or from the app context as a new task. */
    private fun startSettings(action: String): Boolean {
        val launcher = activity ?: context ?: run {
            Log.w(TAG, "openSettings with no activity or context")
            return false
        }

        val intent = Intent(action)
        if (launcher !is Activity) intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)

        return try {
            launcher.startActivity(intent)
            true
        } catch (e: ActivityNotFoundException) {
            Log.e(TAG, "No activity found for $action", e)
            false
        }
    }

    private fun bluetoothAdapter(): BluetoothAdapter? {
        val c = activity ?: context ?: return null
        return (c.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager)?.adapter
    }

    /**
     * Whether the radio is on. Reading [BluetoothAdapter.isEnabled] needs no permission, but a
     * SecurityException here must not take down the picker.
     */
    private fun isRadioOn(adapter: BluetoothAdapter): Boolean = try {
        adapter.isEnabled
    } catch (e: SecurityException) {
        Log.e(TAG, "Could not read the bluetooth adapter state", e)
        false
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity

        binding.addActivityResultListener { requestCode, _, _ ->
            when (requestCode) {
                REQUEST_ENABLE_BLUETOOTH -> {
                    // The adapter state is the verdict, not resultCode: several OEM builds (and
                    // Android 13+) return RESULT_CANCELED even after the user allows, which would
                    // otherwise bounce the agent out to Settings for no reason.
                    val enabled = bluetoothAdapter()?.let(::isRadioOn) ?: false
                    pendingResult?.success(enabled)
                    pendingResult = null
                    true
                }

                else -> false
            }
        }
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        onAttachedToActivity(binding)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        // Keep pendingResult: the dialog is still up and a fresh activity is about to attach.
        activity = null
    }

    override fun onDetachedFromActivity() {
        activity = null
        // The dialog can no longer deliver a result — settle the call rather than leave Dart
        // awaiting a future that will never complete.
        pendingResult?.success(false)
        pendingResult = null
    }
}

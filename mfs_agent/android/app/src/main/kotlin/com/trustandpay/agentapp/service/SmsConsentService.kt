package com.trustandpay.agentapp.service

import android.app.Activity
import android.content.*
import com.google.android.gms.auth.api.phone.SmsRetriever
import com.google.android.gms.common.api.CommonStatusCodes
import com.google.android.gms.common.api.Status

import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import java.util.regex.Pattern
import android.os.Build
import android.telephony.TelephonyManager
import android.util.Log
import androidx.annotation.RequiresApi

/**
 * A SMS consent service for Flutter to handle SMS consent requests.
 *
 * It will listen incoming sms from given sender phone number and will return otp code.
 *
 * @author : Sayedul Haque Sarker Sezan
 * */
class SmsConsentService : FlutterPlugin, MethodCallHandler, ActivityAware {

    private lateinit var channel: MethodChannel
    private var mActivity: Activity? = null

    /**
     * Flag to track registration status.
     * */
    private var isReceiverRegistered = false
    private var regexPattern: String = "\\d{4,6}"

    companion object {
        private const val SMS_CONSENT_REQUEST_CODE = 10020
        private const val CREDENTIAL_PICKER_REQUEST_CODE = 10021
        private const val CHANNEL_NAME = "sms_consent_service"
        private const val TAG = "SmsConsentService"
        private const val NAME = "Sms Consent Service"
    }

    private val smsVerificationReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            if (SmsRetriever.SMS_RETRIEVED_ACTION == intent.action) {
                val extras = intent.extras
                val smsRetrieverStatus = extras?.get(SmsRetriever.EXTRA_STATUS) as Status

                when (smsRetrieverStatus.statusCode) {
                    CommonStatusCodes.SUCCESS -> {
                        val consentIntent: Intent? =
                            extras?.getParcelable(SmsRetriever.EXTRA_CONSENT_INTENT)
                        if (consentIntent != null) {
                            try {
                                mActivity?.startActivityForResult(
                                    consentIntent,
                                    SMS_CONSENT_REQUEST_CODE
                                )
                            } catch (e: Exception) {
                                Log.e(TAG, "$NAME: Error starting consent activity", e)
                                channel.invokeMethod(
                                    "smsConsentError",
                                    "Activity not found for SMS consent."
                                )
                            }
                        }
                    }

                    CommonStatusCodes.TIMEOUT -> {
                        Log.w(TAG, "$NAME: SMS request timed out")
                        // Time out occurred, notify Flutter about the timeout
                        channel.invokeMethod("smsConsentTimeout", null)
                    }
                }
            }
        }
    }

    /**
     * Plugin Initialization and Method Call Handling.
     *
     * Called when the plugin is attached to Flutter,
     * initializing the MethodChannel and setting this
     * as the handler for incoming method calls.
     * */
    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, CHANNEL_NAME)
        channel.setMethodCallHandler(this)
    }

    /**
     * This method will be called when we are initializing the plugin from MainActivity.
     * */
    @RequiresApi(Build.VERSION_CODES.O)
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "requestSms" -> {
                val senderPhoneNumber: String? = call.argument("senderPhoneNumber")
                val getRegexPattern: String = call.argument<String>("regexPattern").toString()
                if (getRegexPattern != "") regexPattern = getRegexPattern

                // Log.d(TAG, "$NAME: Requesting SMS consent for $senderPhoneNumber, regex: $regexPattern")
                try {
                    /**
                     * Register the receiver before requesting consent so we do not
                     * miss a fast SMS that arrives as soon as consent starts.
                     */
                    if (!isReceiverRegistered) {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            mActivity?.registerReceiver(
                                smsVerificationReceiver,
                                IntentFilter(SmsRetriever.SMS_RETRIEVED_ACTION),
                                Context.RECEIVER_EXPORTED
                            )
                        } else {
                            mActivity?.registerReceiver(
                                smsVerificationReceiver,
                                IntentFilter(SmsRetriever.SMS_RETRIEVED_ACTION)
                            )
                        }
                        isReceiverRegistered = true
                    }

                    /**
                     * Starts the SMS consent, prompting the user for verification.
                     * */
                    SmsRetriever.getClient(mActivity!!.applicationContext)
                        .startSmsUserConsent(senderPhoneNumber)
                    result.success("SMS consent initiated")
                } catch (e: Exception) {
                    Log.e(TAG, "Error starting SMS user consent", e)
                    result.error("SMS_CONSENT_ERROR", "Failed to start SMS consent", null)
                }
            }

            /**
             * The unregisterSmsListener method unregisters the receiver
             * using unregisterSmsReceiver() and returns a success message.
             * */
            "unregisterSmsListener" -> {
                unregisterSmsReceiver()
                result.success("$NAME unregistered")
            }

            "requestPhoneNumber" -> {
                Log.d(TAG, "$NAME: Requesting phone number")

                // Using device telephony info instead of deprecated Credentials API
                val phoneNumber = getDevicePhoneNumber()
                channel.invokeMethod("selectedPhoneNumber", phoneNumber)
                result.success(phoneNumber)
            }

            "isSimPresent" -> {
                Log.d(TAG, "$NAME: Checking SIM card")
                val isSimPresent: Boolean = checkSimCard()
                Log.d(TAG, "$NAME: SIM card present: $isSimPresent")
                result.success(isSimPresent)
            }

            else -> result.notImplemented()
        }
    }

    /**
     * Unregisters the method call handler when
     * the plugin is detached from the Flutter engine.
     * */
    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        Log.d(TAG, "onDetachedFromEngine called")
        unregisterSmsReceiver()
        channel.setMethodCallHandler(null)
    }

    /**
     * Called when the plugin attaches to an activity,
     * setting mActivity to the current activity.
     * */
    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        Log.d(TAG, "$NAME attached to activity")
        mActivity = binding.activity

        /**
         * Adds an ActivityResultListener to handle the consent result.
         * */
        binding.addActivityResultListener { requestCode, resultCode, data ->
            when (requestCode) {

                /**
                 * If resultCode is RESULT_OK,
                 * the received SMS message is extracted,
                 * and the OTP is parsed and sent to Flutter.
                 *
                 * The receiver is then unregistered.
                 * */
                SMS_CONSENT_REQUEST_CODE -> {
                    if (resultCode == Activity.RESULT_OK && data != null) {
                        val smsMessage = data.getStringExtra(SmsRetriever.EXTRA_SMS_MESSAGE)
                        val otp: String? = parseOneTimeCode(smsMessage)
                        channel.invokeMethod("receivedSms", otp ?: "")
                        // Log.d(TAG, "$NAME otp: $otp")
                    } else {
                        /**
                         * User denied the consent request.
                         * */
                        channel.invokeMethod("smsConsentDenied", null)
                    }
                    unregisterSmsReceiver()
                    true
                }

                else -> false
            }
        }
    }

    override fun onDetachedFromActivityForConfigChanges() {
        unregisterSmsReceiver()
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        mActivity = binding.activity
    }

    override fun onDetachedFromActivity() {
        unregisterSmsReceiver()
    }

    /**
     * Helper function to parse the OTP (6 digits) code from the SMS message.
     *
     * @param message [String]
     * @return [String]
     * */
    private fun parseOneTimeCode(message: String?): String? {
        val pattern = Pattern.compile(regexPattern)
        return message?.let {
            val matcher = pattern.matcher(it)
            if (matcher.find()) matcher.group(0) else null
        }
    }

    /**
     * Function to unregister SMS receiver only if it's registered.
     * */
    private fun unregisterSmsReceiver() {
        if (isReceiverRegistered) {
            try {
                mActivity?.unregisterReceiver(smsVerificationReceiver)
                isReceiverRegistered = false
                Log.d(TAG, "$NAME unregistered")
            } catch (e: IllegalArgumentException) {
                Log.w(TAG, "Receiver already unregistered")
            }
        } else {
            Log.d(TAG, "Attempted to unregister $NAME receiver, but it was not registered.")
        }
    }

    /**
     * Get device phone number using TelephonyManager (requires READ_PHONE_STATE permission)
     * Alternative approach to deprecated Credentials API
     */
    @RequiresApi(Build.VERSION_CODES.O)
    private fun getDevicePhoneNumber(): String? {
        return try {
            val telephonyManager = mActivity?.getSystemService(Context.TELEPHONY_SERVICE) as TelephonyManager
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                // For Android 12 and above, use the new method
                telephonyManager.line1Number?.takeIf { it.isNotBlank() }
            } else {
                @Suppress("DEPRECATION")
                telephonyManager.line1Number?.takeIf { it.isNotBlank() }
            }
        } catch (e: SecurityException) {
            Log.w(TAG, "READ_PHONE_STATE permission not granted")
            null
        } catch (e: Exception) {
            Log.e(TAG, "Error getting phone number", e)
            null
        }
    }

    /**
     * Check if the device has a SIM card.
     *
     * @return [Boolean] true if the device has a SIM card, false otherwise.
     * */
    private fun checkSimCard(): Boolean {
        val telephonyManager =
            mActivity?.getSystemService(Context.TELEPHONY_SERVICE) as TelephonyManager
        return telephonyManager.simState != TelephonyManager.SIM_STATE_ABSENT
    }
}
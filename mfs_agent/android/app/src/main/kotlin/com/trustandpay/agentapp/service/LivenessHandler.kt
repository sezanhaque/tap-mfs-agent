package com.trustandpay.agentapp.service

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.util.Log
import androidx.core.graphics.toColorInt
import com.sscl.liveness.api.sscl_liveness_sdk
import com.trustandpay.agentapp.service.LivenessErrorCode
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry

class LivenessHandler :
    FlutterPlugin,
    MethodChannel.MethodCallHandler,
    ActivityAware,
    PluginRegistry.ActivityResultListener {
    
    companion object {
        private const val CHANNEL_NAME = "com.trustandpay.agentapp/liveness_sdk"
        private const val LIVENESS_REQUEST_CODE = 9001
        private val TAG = LivenessHandler::class.java.simpleName
    }

    private lateinit var channel: MethodChannel
    private var activity: Activity? = null
    private var appContext: Context? = null
    private var pendingResult: MethodChannel.Result? = null
    private var activityBinding: ActivityPluginBinding? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        appContext = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, CHANNEL_NAME)
        channel.setMethodCallHandler(this)

        Log.i(TAG, "onAttachedToEngine: $appContext")
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        Log.i(TAG, "onMethodCall: ${call.method}")

        when (call.method) {
            "startLiveness" -> {
                val referenceId = call.argument<String>("referenceId")
                val apiKey = call.argument<String>("apiKey")
                if (apiKey == null) {
                    Log.e(TAG, "apiKey is required")
                    val error = LivenessErrorCode.INVALID_ARGUMENT
                    result.error(error.code, "apiKey is required", mapOf("messageKey" to error.messageKey))
                    return
                }
                val voiceEnabled = call.argument<Boolean>("voiceEnabled") ?: false
                val language = call.argument<String>("language") ?: "en"
                val mobileNumber = call.argument<String>("mobileNumber") ?: ""
                val primaryColor = call.argument<String>("primaryColor") ?: "#00B446"
                primaryColor.toColorInt()

                startLiveness(apiKey, referenceId, mobileNumber, voiceEnabled, language, primaryColor, result)
            }
            "getRawResponse" -> {
                val responseId = call.argument<String>("responseId")
                if (responseId == null) {
                    Log.e(TAG, "responseId is required")
                    val error = LivenessErrorCode.INVALID_ARGUMENT
                    result.error(error.code, "responseId is required", mapOf("messageKey" to error.messageKey))
                    return
                }
                getRawResponse(responseId, result)
            }
            else -> result.notImplemented()
        }
    }

    private fun startLiveness(apiKey: String, referenceId: String, mobileNumber: String, voiceEnabled: Boolean, language: String, primaryColor: String, result: MethodChannel.Result) {
        Log.i(TAG, "startLiveness: referenceId=$referenceId, voiceEnabled=$voiceEnabled, language=$language")
        
        // Validate activity
        val currentActivity = activity ?: run {
            Log.e(TAG, "Activity is null")
            val error = LivenessErrorCode.NO_ACTIVITY
            result.error(
                error.code,
                "Activity not available",
                mapOf("messageKey" to error.messageKey)
            )
            return
        }

        // Check if there's already a pending result
        if (pendingResult != null) {
            Log.w(TAG, "Liveness check already in progress")
            val error = LivenessErrorCode.ALREADY_IN_PROGRESS
            result.error(
                error.code,
                "Liveness check is already in progress",
                mapOf("messageKey" to error.messageKey)
            )
            return
        }

        // Validate API key
        if (apiKey.isEmpty()) {
            Log.e(TAG, "API key is empty")
            val error = LivenessErrorCode.INVALID_API_KEY
            result.error(
                error.code,
                "API key cannot be empty",
                mapOf("messageKey" to error.messageKey)
            )
            return
        }

        pendingResult = result

        try {
            val intent = sscl_liveness_sdk.buildIntent(currentActivity, apiKey, referenceId, mobileNumber, voiceEnabled, language, primaryColor,
            stepOneInstruction = false,
            stepTwoInstruction = false,
            stepThreeInstruction = false    
            )
            currentActivity.startActivityForResult(intent, LIVENESS_REQUEST_CODE)
            Log.i(TAG, "Liveness activity started successfully")
        } catch (e: SecurityException) {
            Log.e(TAG, "Permission error starting liveness activity", e)
            val error = LivenessErrorCode.PERMISSION_DENIED
            result.error(
                error.code,
                "Camera permission denied: ${e.message}",
                mapOf("messageKey" to error.messageKey)
            )
            pendingResult = null
        } catch (e: IllegalArgumentException) {
            Log.e(TAG, "Invalid argument for liveness SDK", e)
            val error = LivenessErrorCode.INVALID_SDK_ARGUMENT
            result.error(
                error.code,
                "Invalid SDK configuration: ${e.message}",
                mapOf("messageKey" to error.messageKey)
            )
            pendingResult = null
        } catch (e: Exception) {
            Log.e(TAG, "Error starting liveness activity", e)
            val error = LivenessErrorCode.START_ACTIVITY_ERROR
            result.error(
                error.code,
                "Failed to start liveness verification: ${e.message}",
                mapOf(
                    "messageKey" to error.messageKey,
                    "exception" to e.javaClass.simpleName
                )
            )
            pendingResult = null
        }
    }

    private fun getRawResponse(responseId: String, result: MethodChannel.Result) {
        Log.i(TAG, "getRawResponse: responseId=$responseId")
        
        // Validate responseId
        if (responseId.isEmpty()) {
            Log.e(TAG, "ResponseId is empty")
            val error = LivenessErrorCode.INVALID_RESPONSE_ID
            result.error(
                error.code,
                "Response ID cannot be empty",
                mapOf("messageKey" to error.messageKey)
            )
            return
        }
        
        try {
            val rawResponse = sscl_liveness_sdk.getRawResponse(responseId)
            
            if (rawResponse.isNullOrEmpty()) {
                Log.e(TAG, "Raw response is null or empty for responseId: $responseId")
                val error = LivenessErrorCode.EMPTY_RAW_RESPONSE
                result.error(
                    error.code,
                    "Raw response is null or empty",
                    mapOf(
                        "messageKey" to error.messageKey,
                        "responseId" to responseId
                    )
                )
                return
            }
            
            Log.i(TAG, "Raw response retrieved successfully (${rawResponse.length} characters)")
            result.success(rawResponse)
        } catch (e: IllegalArgumentException) {
            Log.e(TAG, "Invalid response ID: $responseId", e)
            val error = LivenessErrorCode.INVALID_RESPONSE_ID_FORMAT
            result.error(
                error.code,
                "Invalid response ID format: ${e.message}",
                mapOf(
                    "messageKey" to error.messageKey,
                    "responseId" to responseId
                )
            )
        } catch (e: Exception) {
            Log.e(TAG, "Error getting raw response for responseId: $responseId", e)
            val error = LivenessErrorCode.RAW_RESPONSE_ERROR
            result.error(
                error.code,
                "Failed to retrieve raw response: ${e.message}",
                mapOf(
                    "messageKey" to error.messageKey,
                    "responseId" to responseId,
                    "exception" to e.javaClass.simpleName
                )
            )
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        Log.i(TAG, "onActivityResult: requestCode=$requestCode, resultCode=$resultCode")
        if (requestCode == LIVENESS_REQUEST_CODE) {
            pendingResult?.let { callback ->
                try {
                    // Handle user cancellation
                    if (resultCode == Activity.RESULT_CANCELED) {
                        Log.w(TAG, "User cancelled liveness verification")
                        val error = LivenessErrorCode.USER_CANCELLED
                        callback.error(
                            error.code,
                            "Liveness verification was cancelled",
                            mapOf(
                                "messageKey" to error.messageKey,
                                "resultCode" to resultCode
                            )
                        )
                        pendingResult = null
                        return true
                    }

                    val sdkResult = sscl_liveness_sdk.parseResult(data)
                    Log.i(TAG, "sdkResult: $sdkResult")

                    if (sdkResult == null) {
                        Log.e(TAG, "SDK returned null result")
                        val error = LivenessErrorCode.SDK_NULL_RESULT
                        callback.error(
                            error.code,
                            "No result returned from liveness SDK",
                            mapOf(
                                "messageKey" to error.messageKey,
                                "resultCode" to resultCode
                            )
                        )
                        pendingResult = null
                        return true
                    }

                    // Check for SDK errors
                    if (!sdkResult.errorMessage.isNullOrEmpty()) {
                        Log.e(TAG, "SDK Error: ${sdkResult.errorMessage}")
                        val error = LivenessErrorCode.SDK_ERROR
                        callback.error(
                            error.code,
                            sdkResult.errorMessage ?: "Unknown SDK error",
                            mapOf(
                                "messageKey" to error.messageKey,
                                "match" to sdkResult.match,
                                "livenessOk" to sdkResult.livenessOk
                            )
                        )
                        pendingResult = null
                        return true
                    }

                    // Check liveness verification status
                    if (!sdkResult.match || !sdkResult.livenessOk) {
                        val errorReason = when {
                            !sdkResult.livenessOk -> "Liveness check failed"
                            !sdkResult.match -> "Face match failed"
                            else -> "Verification failed"
                        }
                        Log.w(TAG, errorReason)
                        val error = LivenessErrorCode.VERIFICATION_FAILED
                        callback.error(
                            error.code,
                            errorReason,
                            mapOf(
                                "messageKey" to error.messageKey,
                                "match" to sdkResult.match,
                                "livenessOk" to sdkResult.livenessOk,
                                "responseId" to sdkResult.responseId
                            )
                        )
                        pendingResult = null
                        return true
                    }

                    // Check if responseId is available
                    if (sdkResult.responseId.isNullOrEmpty()) {
                        Log.e(TAG, "ResponseId is null or empty")
                        val error = LivenessErrorCode.MISSING_RESPONSE_ID
                        callback.error(
                            error.code,
                            "Response ID not available from SDK",
                            mapOf(
                                "messageKey" to error.messageKey,
                                "match" to sdkResult.match,
                                "livenessOk" to sdkResult.livenessOk
                            )
                        )
                        pendingResult = null
                        return true
                    }

                    // Success case
                    Log.i(TAG, "Liveness verification successful")
                    callback.success(
                        mapOf(
                            "match" to sdkResult.match,
                            "livenessOk" to sdkResult.livenessOk,
                            "responseId" to sdkResult.responseId,
                            "error" to null
                        )
                    )
                } catch (e: Exception) {
                    Log.e(TAG, "Exception in onActivityResult", e)
                    val error = LivenessErrorCode.PROCESSING_ERROR
                    callback.error(
                        error.code,
                        "Failed to process liveness result: ${e.message}",
                        mapOf(
                            "messageKey" to error.messageKey,
                            "exception" to e.javaClass.simpleName
                        )
                    )
                }
            } ?: run {
                Log.e(TAG, "pendingResult is null, cannot send result")
            }

            pendingResult = null
            return true
        }
        return false
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        Log.i(TAG, "onAttachedToActivity")
        activity = binding.activity
        activityBinding = binding
        binding.addActivityResultListener(this)
    }

    override fun onDetachedFromActivity() {
        activityBinding?.removeActivityResultListener(this)
        activityBinding = null
        activity = null
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activityBinding?.removeActivityResultListener(this)
        activityBinding = null
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
        activityBinding = binding
        binding.addActivityResultListener(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        appContext = null
    }
}
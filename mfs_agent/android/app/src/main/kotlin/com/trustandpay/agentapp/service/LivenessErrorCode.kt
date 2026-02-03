package com.trustandpay.agentapp.service

enum class LivenessErrorCode(val code: String, val messageKey: String) {
    // User Actions
    USER_CANCELLED("USER_CANCELLED", "liveness_error_user_cancelled"),
    
    // SDK Errors
    SDK_NULL_RESULT("SDK_NULL_RESULT", "liveness_error_sdk_null_result"),
    SDK_ERROR("SDK_ERROR", "liveness_error_sdk_error"),
    
    // Verification Failures
    VERIFICATION_FAILED("VERIFICATION_FAILED", "liveness_error_verification_failed"),
    MISSING_RESPONSE_ID("MISSING_RESPONSE_ID", "liveness_error_missing_response_id"),
    
    // Activity & Configuration Errors
    NO_ACTIVITY("NO_ACTIVITY", "liveness_error_no_activity"),
    ALREADY_IN_PROGRESS("ALREADY_IN_PROGRESS", "liveness_error_already_in_progress"),
    INVALID_API_KEY("INVALID_API_KEY", "liveness_error_invalid_api_key"),
    INVALID_ARGUMENT("INVALID_ARGUMENT", "liveness_error_invalid_argument"),
    
    // Permission Errors
    PERMISSION_DENIED("PERMISSION_DENIED", "liveness_error_permission_denied"),
    
    // SDK Configuration Errors
    INVALID_SDK_ARGUMENT("INVALID_SDK_ARGUMENT", "liveness_error_invalid_sdk_argument"),
    START_ACTIVITY_ERROR("START_ACTIVITY_ERROR", "liveness_error_start_activity"),
    
    // Raw Response Errors
    INVALID_RESPONSE_ID("INVALID_RESPONSE_ID", "liveness_error_invalid_response_id"),
    EMPTY_RAW_RESPONSE("EMPTY_RAW_RESPONSE", "liveness_error_empty_raw_response"),
    INVALID_RESPONSE_ID_FORMAT("INVALID_RESPONSE_ID_FORMAT", "liveness_error_invalid_response_id_format"),
    RAW_RESPONSE_ERROR("RAW_RESPONSE_ERROR", "liveness_error_raw_response"),
    
    // General Errors
    PROCESSING_ERROR("PROCESSING_ERROR", "liveness_error_processing"),
    UNKNOWN_ERROR("UNKNOWN_ERROR", "liveness_error_unknown");
    
    companion object {
        fun fromCode(code: String): LivenessErrorCode? {
            return values().find { it.code == code }
        }
    }
}

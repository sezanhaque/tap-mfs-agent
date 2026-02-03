import 'package:get/get.dart';

/// Error codes for liveness verification
///
/// These codes match the error codes from the native Android implementation
enum LivenessErrorCode {
  // User Actions
  userCancelled('USER_CANCELLED', 'liveness_error_user_cancelled'),

  // SDK Errors
  sdkNullResult('SDK_NULL_RESULT', 'liveness_error_sdk_null_result'),
  sdkError('SDK_ERROR', 'liveness_error_sdk_error'),

  // Verification Failures
  verificationFailed(
    'VERIFICATION_FAILED',
    'liveness_error_verification_failed',
  ),
  missingResponseId(
    'MISSING_RESPONSE_ID',
    'liveness_error_missing_response_id',
  ),

  // Activity & Configuration Errors
  noActivity('NO_ACTIVITY', 'liveness_error_no_activity'),
  alreadyInProgress(
    'ALREADY_IN_PROGRESS',
    'liveness_error_already_in_progress',
  ),
  invalidApiKey('INVALID_API_KEY', 'liveness_error_invalid_api_key'),
  invalidArgument('INVALID_ARGUMENT', 'liveness_error_invalid_argument'),

  // Permission Errors
  permissionDenied('PERMISSION_DENIED', 'liveness_error_permission_denied'),

  // SDK Configuration Errors
  invalidSdkArgument(
    'INVALID_SDK_ARGUMENT',
    'liveness_error_invalid_sdk_argument',
  ),
  startActivityError('START_ACTIVITY_ERROR', 'liveness_error_start_activity'),

  // Raw Response Errors
  invalidResponseId(
    'INVALID_RESPONSE_ID',
    'liveness_error_invalid_response_id',
  ),
  emptyRawResponse('EMPTY_RAW_RESPONSE', 'liveness_error_empty_raw_response'),
  invalidResponseIdFormat(
    'INVALID_RESPONSE_ID_FORMAT',
    'liveness_error_invalid_response_id_format',
  ),
  rawResponseError('RAW_RESPONSE_ERROR', 'liveness_error_raw_response'),
  parseError('PARSE_ERROR', 'liveness_error_parse'),

  // General Errors
  processingError('PROCESSING_ERROR', 'liveness_error_processing'),
  unknownError('UNKNOWN_ERROR', 'liveness_error_unknown');

  const LivenessErrorCode(this.code, this.messageKey);

  final String code;
  final String messageKey;

  /// Get translated user message using GetX .tr
  String get userMessage => messageKey.tr;

  /// Get error code from string
  static LivenessErrorCode? fromCode(String code) {
    try {
      return LivenessErrorCode.values.firstWhere((e) => e.code == code);
    } catch (e) {
      return null;
    }
  }

  /// Get error code from message key
  static LivenessErrorCode? fromMessageKey(String key) {
    try {
      return LivenessErrorCode.values.firstWhere((e) => e.messageKey == key);
    } catch (e) {
      return null;
    }
  }
}

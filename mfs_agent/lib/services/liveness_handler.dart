import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/services.dart';

import '../helper/colors_utils.dart' as ColorsUtils;
import '../models/liveness/liveness_model.dart';
import '../models/liveness/liveness_response.dart';
import '../util/app_constants.dart';
import '../view/commonComponents/custom_snackbar.dart';
import 'liveness_error_code.dart';

/// Handler for liveness verification SDK integration
class LivenessHandler {
  static const String _tag = 'LivenessHandler';

  static const MethodChannel _channel = MethodChannel(
    '${AppConstants.APP_PACKAGE_NAME}/liveness_sdk',
  );

  /// Starts the liveness verification process
  ///
  /// Throws [LivenessException] if verification fails or encounters an error
  ///
  /// Parameters:
  /// - [apiKey]: API key for the liveness SDK
  /// - [referenceId]: Optional reference ID for the verification session
  /// - [voiceEnabled]: Whether to enable video recording during verification
  /// - [language]: Language code for SDK UI (default: 'en')
  static Future<LivenessModel> start({
    required String apiKey,
    required String referenceId,
    required String mobileNumber,
    bool voiceEnabled = false,
    String language = 'en',
  }) async {
    developer.log(
      'Starting liveness verification',
      name: _tag,
      error:
          'referenceId: $referenceId, voiceEnabled: $voiceEnabled, language: $language',
    );

    try {
      // Validate inputs
      if (apiKey.isEmpty) {
        final error = LivenessErrorCode.invalidApiKey;
        showCustomSnackBar(error.userMessage, isError: true);
        throw LivenessException(
          errorCode: error,
          message: 'API key cannot be empty',
        );
      }

      // Call native method to start liveness
      final result = await _channel.invokeMethod("startLiveness", {
        "apiKey": apiKey,
        "referenceId": referenceId,
        "mobileNumber": mobileNumber,
        "voiceEnabled": voiceEnabled,
        "language": language,
        "primaryColor": ColorsUtils.PrimaryColor.toString(),
      });

      developer.log('Liveness verification result: $result', name: _tag);

      final resultMap = Map<String, dynamic>.from(result);
      final livenessModel = LivenessModel.fromMap(resultMap);

      developer.log(
        'Liveness verification completed',
        name: _tag,
        error:
            'match: ${livenessModel.match}, livenessOk: ${livenessModel.livenessOk}',
      );

      // Check if liveness was successful and responseId is available
      if (livenessModel.match == true &&
          livenessModel.livenessOk == true &&
          livenessModel.responseId != null &&
          livenessModel.responseId!.isNotEmpty) {
        try {
          developer.log(
            'Fetching raw response',
            name: _tag,
            error: 'responseId: ${livenessModel.responseId}',
          );

          // Get the raw response using responseId
          final rawResponse = await getRawResponse(livenessModel.responseId!);

          developer.log(
            'Raw response retrieved successfully $rawResponse',
            name: _tag,
          );

          // Update the model with the raw response
          return livenessModel.copyWith(rawResponse: rawResponse);
        } on LivenessException catch (e) {
          developer.log(
            'Failed to get raw response',
            name: _tag,
            error: e.toString(),
          );

          // Show error to user
          showCustomSnackBar(e.userMessage, isError: true);

          // Return model without raw response but preserve the error
          return livenessModel.copyWith(error: e.message);
        }
      } else {
        // Verification failed - show translated error message
        final errorCode = LivenessErrorCode.verificationFailed;
        showCustomSnackBar(errorCode.userMessage, isError: true);
      }

      return livenessModel;
    } on PlatformException catch (e) {
      developer.log(
        'Platform exception during liveness verification',
        name: _tag,
        error: e.toString(),
      );

      // Parse error code from platform exception - this automatically translates via .tr
      final errorCode =
          LivenessErrorCode.fromCode(e.code) ?? LivenessErrorCode.unknownError;

      // Show translated error message to user
      showCustomSnackBar(errorCode.userMessage, isError: true);

      throw LivenessException(
        errorCode: errorCode,
        message: e.message ?? 'Unknown error',
        details: e.details is Map ? Map<String, dynamic>.from(e.details) : null,
      );
    } catch (e) {
      developer.log(
        'Unexpected error during liveness verification',
        name: _tag,
        error: e.toString(),
      );

      final errorCode = LivenessErrorCode.unknownError;

      // Show error to user
      showCustomSnackBar(errorCode.userMessage, isError: true);

      throw LivenessException(errorCode: errorCode, message: e.toString());
    }
  }

  /// Retrieves the raw JSON response from the liveness SDK and parses it
  ///
  /// Throws [LivenessException] if unable to retrieve or parse the response
  static Future<LivenessResponse> getRawResponse(String responseId) async {
    if (responseId.isEmpty) {
      throw LivenessException(
        errorCode: LivenessErrorCode.invalidResponseId,
        message: 'Response ID cannot be empty',
      );
    }

    try {
      final rawResponse = await _channel.invokeMethod<String>(
        "getRawResponse",
        {"responseId": responseId},
      );

      if (rawResponse == null || rawResponse.isEmpty) {
        throw LivenessException(
          errorCode: LivenessErrorCode.emptyRawResponse,
          message: 'Raw response is null or empty',
        );
      }

      // Parse the raw JSON response into LivenessResponse model
      try {
        final Map<String, dynamic> jsonMap = json.decode(rawResponse);
        return LivenessResponse.fromMap(jsonMap);
      } catch (parseError) {
        developer.log(
          'Failed to parse raw response JSON',
          name: _tag,
          error: parseError.toString(),
        );
        throw LivenessException(
          errorCode: LivenessErrorCode.parseError,
          message: 'Failed to parse liveness response: $parseError',
        );
      }
    } on PlatformException catch (e) {
      developer.log(
        'Platform exception while getting raw response',
        name: _tag,
        error: e.toString(),
      );

      // Parse error code from platform exception
      final errorCode =
          LivenessErrorCode.fromCode(e.code) ??
          LivenessErrorCode.rawResponseError;

      throw LivenessException(
        errorCode: errorCode,
        message: e.message ?? 'Failed to get raw response',
        details: e.details is Map ? Map<String, dynamic>.from(e.details) : null,
      );
    } catch (e) {
      developer.log(
        'Unexpected error while getting raw response',
        name: _tag,
        error: e.toString(),
      );

      throw LivenessException(
        errorCode: LivenessErrorCode.unknownError,
        message: e.toString(),
      );
    }
  }
}

/// Exception thrown when liveness verification fails
class LivenessException implements Exception {
  final LivenessErrorCode errorCode;
  final String message;
  final Map<String, dynamic>? details;

  LivenessException({
    required this.errorCode,
    required this.message,
    this.details,
  });

  String get code => errorCode.code;
  String get userMessage => errorCode.userMessage;

  @override
  String toString() => 'LivenessException($code): $message';
}

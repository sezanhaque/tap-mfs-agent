import 'package:flutter/services.dart';

import '../helper/app_utlis.dart';

/// Service to handle SMS consent for OTP autofill.
///
/// It uses MethodChannel to communicate with platform specific code.
///
/// It provides:
/// - A method to register a listener to receive SMS messages.
/// - A method to request SMS consent.
/// - A method to unregister SMS listener.
/// - A method to update SMS listener.
/// - A method to dispose the service.
/// - A method to request user's phone number.
/// - A method to update phone number listener.
///
/// Usage:
/// ```
/// final SmsConsentService _smsConsentService = SmsConsentService(smsListener: (sms) {
///   // handle received SMS
/// });
///
/// // request SMS consent with pattern
/// _smsConsentService.requestSmsConsent(senderPhoneNumber: "1234567890", regexPattern: "\\d{4,6}");
///
/// // update SMS listener
/// _smsConsentService.updateSmsListener((sms) {
///   // handle received SMS
/// });
///
/// // unregister SMS listener
/// _smsConsentService.unregisterSmsListener();
///
/// // dispose the service
/// _smsConsentService.dispose();
///
/// // request user's phone number
/// _smsConsentService.requestPhoneNumber();
///
/// // update phone number listener
/// _smsConsentService.updatePhoneNumberListener((phoneNumber) {
///   // handle selected phone number
/// });
/// ```
///
/// @author [Sayedul Haque Sarker] <sezansarker@gmail.com>
class SmsConsentService {
  static const MethodChannel _channel = const MethodChannel(
    'sms_consent_service',
  );

  Function? _smsListener;
  String? _receivedSms;
  String? get receivedSms => _receivedSms;

  Function? _phoneNumberListener;
  String? _selectedPhoneNumber;
  String? get selectedPhoneNumber => _selectedPhoneNumber;

  SmsConsentService({
    Function? phoneNumberListener,
    Function? smsListener,
    Function? onSmsConsentDenied,
  }) {
    _smsListener = smsListener;

    /// Register a listener to receive SMS messages.
    _channel.setMethodCallHandler((MethodCall call) async {
      if (call.method == 'selectedPhoneNumber') {
        _selectedPhoneNumber = call.arguments;
        if (_phoneNumberListener != null)
          _phoneNumberListener!(_selectedPhoneNumber!);
      } else if (call.method == 'receivedSms') {
        _receivedSms = call.arguments;
        if (_smsListener != null) _smsListener!(_receivedSms!);
      } else if (call.method == "smsConsentDenied") {
        onSmsConsentDenied?.call();
      }
    });
  }

  /// Dispose the service.
  void dispose() {
    _receivedSms = null;
    _smsListener = null;
    unregisterSmsListener();

    _selectedPhoneNumber = null;
    _phoneNumberListener = null;
  }

  /// Request SMS consent.
  ///
  /// [senderPhoneNumber] is the phone number of the sender of the SMS message.
  ///
  /// [regexPattern] is the regular expression pattern to match the SMS message.
  ///
  /// The default pattern is '\\d{4,6}' which matches 4 to 6 digits.
  Future<void> requestSmsConsent({
    String? senderPhoneNumber,
    String regexPattern = '\\d{4,6}',
  }) async {
    await _channel.invokeMethod('requestSms', {
      "senderPhoneNumber": senderPhoneNumber,
      "regexPattern": regexPattern,
    });
  }

  /// Update SMS listener.
  ///
  /// [smsListener] is the new SMS listener to receive SMS messages.
  void updateSmsListener(Function? smsListener) {
    _smsListener = smsListener;
  }

  /// Unregister SMS listener.
  ///
  /// This method should be called when the app is no longer interested in receiving SMS messages.
  Future<void> unregisterSmsListener() async {
    try {
      await _channel.invokeMethod('unregisterSmsListener');
    } on PlatformException catch (e) {
      print("Failed to unregister SMS listener: ${e.message}");
    }
  }

  /// Request user's phone number.
  void requestPhoneNumber() async =>
      await _channel.invokeMethod('requestPhoneNumber');

  /// Update phone number listener.
  void updatePhoneNumberListener(Function? phoneNumberListener) {
    _phoneNumberListener = phoneNumberListener;
  }

  /// Check if SIM card is present.
  ///
  /// Returns true if SIM card is present, false otherwise.
  static Future<bool> isSimPresent() async {
    try {
      final bool isSimPresent = await _channel.invokeMethod('isSimPresent');
      return isSimPresent;
    } on PlatformException catch (e) {
      print("Failed to check SIM state: '${e.message}'.");
      return false; // Return false or handle the error as needed
    }
  }
}

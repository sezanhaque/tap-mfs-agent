import 'package:flutter/services.dart';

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
///
/// Usage:
/// ```
/// final SmsConsentService _smsConsentService = SmsConsentService(smsListener: (sms) {
///   // handle received SMS
/// });
///
/// // request SMS consent
/// _smsConsentService.requestSmsConsent(senderPhoneNumber: "1234567890");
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
/// ```
///
/// @author [Sayedul Haque Sarker] <sezansarker@gmail.com>
class SmsConsentService {
  static const MethodChannel _channel =
      const MethodChannel('sms_consent_service');

  Function? _smsListener;
  String? _receivedSms;

  String? get receivedSms => _receivedSms;

  SmsConsentService({Function? smsListener, Function? onDenied}) {
    _smsListener = smsListener;

    /// Register a listener to receive SMS messages.
    _channel.setMethodCallHandler((MethodCall call) async {
      if (call.method == 'receivedSms') {
        _receivedSms = call.arguments;
        if (_smsListener != null) _smsListener!(_receivedSms!);
      } else if (call.method == "smsConsentDenied") {
        onDenied?.call();
      }
    });
  }

  /// Dispose the service.
  void dispose() {
    _receivedSms = null;
    _smsListener = null;
    unregisterSmsListener();
  }

  /// Request SMS consent.
  /// 
  /// [senderPhoneNumber] is the phone number of the sender of the SMS message.
  Future<void> requestSmsConsent({String? senderPhoneNumber}) async {
    await _channel
        .invokeMethod('requestSms', {"senderPhoneNumber": senderPhoneNumber});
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
}

import 'package:flutter/services.dart';

import '../../util/app_constants.dart';

/// Dart side of the application-layer AES-256-CBC payload encryption.
///
/// All crypto lives in Kotlin (`security/PayloadCrypto.kt` — byte-for-byte the
/// Customer App's implementation: key = IV(16) ‖ nativeOffset(16), cipher
/// AES/CBC/PKCS5Padding, output Base64(IV ‖ ciphertext) NO_WRAP). Dart only
/// ships plaintext/blobs over the `secure_transport` MethodChannel, so the key
/// offset never crosses into the Dart heap.
///
/// Environment: the per-environment key offset (staging vs production) follows
/// [AppConstants.app_mode] — the Flutter analog of the Customer App's manual
/// BASE_URL switch in ApiVariables — passed to Kotlin with every call.
///
/// Fail-safe (no-plaintext rule): [encrypt] RETHROWS channel failures — a
/// missing native lib or unrecoverable offset must FAIL the request, never
/// fall back to sending plaintext. [decrypt] also throws on failure; the
/// interceptor catches it and falls back to the raw response body (a
/// non-envelope response must never break downstream error handling).
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class PayloadCrypto {
  static const MethodChannel _channel =
      MethodChannel('${AppConstants.APP_PACKAGE_NAME}/secure_transport');

  static bool get _production =>
      AppConstants.app_mode == APP_MODE.PRODUCTION;

  /// Encrypts [plaintext] with a fresh random IV (generated natively).
  /// Returns the Base64(IV ‖ ciphertext) blob. Throws on any failure — the
  /// caller must fail the request, never send plaintext.
  Future<String> encrypt(Uint8List plaintext) async {
    final String? blob = await _channel.invokeMethod<String>(
      'encryptPayload',
      <String, dynamic>{'plaintext': plaintext, 'production': _production},
    );
    if (blob == null) {
      throw PlatformException(
        code: 'SECURE_TRANSPORT_ERROR',
        message: 'encryptPayload returned null',
      );
    }
    return blob;
  }

  /// Decrypts a Base64(IV ‖ ciphertext) blob produced by the server
  /// middleware. Throws on malformed input — the interceptor catches and
  /// falls back to the raw body.
  Future<Uint8List> decrypt(String blob) async {
    final Uint8List? plaintext = await _channel.invokeMethod<Uint8List>(
      'decryptPayload',
      <String, dynamic>{'blob': blob, 'production': _production},
    );
    if (plaintext == null) {
      throw PlatformException(
        code: 'SECURE_TRANSPORT_ERROR',
        message: 'decryptPayload returned null',
      );
    }
    return plaintext;
  }
}

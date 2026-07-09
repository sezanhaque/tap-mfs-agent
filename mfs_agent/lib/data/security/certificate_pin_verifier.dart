import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../util/app_constants.dart';

/// Dart side of the Level 1 SSL-pin check.
///
/// Sends the leaf certificate's DER bytes over the `secure_transport`
/// MethodChannel; Kotlin reconstructs the certificate, derives the SPKI via
/// `publicKey.encoded` (the exact bytes the Customer App hashes) and compares
/// natively through `TapCodec.fmt`. See `SecureTransportService.kt`.
///
/// Verdicts are cached per certificate (keyed by SHA-256 of the DER) so pooled
/// connections don't pay a channel round trip each time.
///
/// Fail-to-degraded: a channel-level failure never blocks the connection —
/// platform TLS validation has already passed by the time this runs — mirroring
/// the Customer App's `PinnedTrustManager` policy for a broken native layer.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class CertificatePinVerifier {
  static const MethodChannel _channel =
      MethodChannel('${AppConstants.APP_PACKAGE_NAME}/secure_transport');

  static const int _maxCacheEntries = 32;

  /// hex(sha256(cert.der)) -> verdict.
  final Map<String, bool> _cache = {};

  /// True when the connection may proceed; false on a configured-pin mismatch.
  Future<bool> verify(X509Certificate cert) async {
    final Uint8List der = cert.der;
    final String key = sha256.convert(der).toString();

    final bool? cached = _cache[key];
    if (cached != null) return cached;

    bool ok;
    try {
      ok = await _channel.invokeMethod<bool>('verifyLeafCertificate', der) ??
          false;
    } on PlatformException catch (e) {
      // Degraded, not silent: platform TLS already validated the chain, and the
      // native side latches secLibLoadFailed for the backend.
      if (kDebugMode) {
        print('====> PinVerifier channel failed: ${e.code} ${e.message}');
      }
      ok = true;
    }

    if (_cache.length >= _maxCacheEntries) {
      _cache.remove(_cache.keys.first);
    }
    _cache[key] = ok;
    return ok;
  }
}

import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../util/app_constants.dart';
import '../security/payload_crypto.dart';

/// Transparent application-layer encryption for API calls.
///
/// The Flutter analog of the Customer App's `security/net/EncryptionInterceptor`
/// (OkHttp), applied inside `PinnedIoClient.send()` — the last hop before the
/// wire, so it sees the final headers (auth, msisdn, deviceId, X-Risk-Signals
/// are all attached by the `ApiClient` request modifiers, which run earlier).
///
/// Outbound: the original JSON request body is encrypted by [PayloadCrypto]
/// and wrapped as `{"data":"<encrypted>"}`. Inbound: a `{"data":"<encrypted>"}`
/// envelope is decrypted back to the original JSON before GetConnect's body
/// decoder sees it — repositories, controllers and response models are
/// untouched.
///
/// Endpoint allowlist ([AppConstants.API_ENCRYPTION_ALLOWLIST]):
///  - NON-EMPTY → only requests whose URL path ends with a listed endpoint get
///    the full treatment (headers + body encrypted, response decrypted); every
///    other request and its response pass through **fully untouched**
///    (plaintext headers included).
///  - EMPTY → every request is encrypted/decrypted.
///  Matching is a path-suffix check (query string excluded), identical to the
///  Customer App's rule.
///
/// Rules (all mirrored from the Customer App):
///  - GET / no-body requests fall through untouched (body encryption only
///    applies when a body exists); header encryption still applies on
///    allowlisted endpoints.
///  - Header encryption is ON by default for the app's regular headers except
///    `Accept-Language` and `Content-Type`, which the server framework reads
///    before the decrypting middleware.
///  - A non-envelope response (error page, empty body, plain JSON while the
///    server flag is off) must NEVER throw — it passes through unchanged.
///  - If the native key offset is unavailable, [PayloadCrypto.encrypt] throws:
///    the call fails through the normal error path and plaintext is never sent.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class EncryptionInterceptor {
  EncryptionInterceptor({
    PayloadCrypto? crypto,
    this.encryptHeaders = true,
    this.headerAllowlist = defaultEncryptedHeaders,
    this.endpointAllowlist = AppConstants.API_ENCRYPTION_ALLOWLIST,
  }) : _crypto = crypto ?? PayloadCrypto();

  /// Regular app headers (added by the `ApiClient` request modifiers) whose
  /// VALUES are encrypted before send. The server middleware decrypts them.
  /// Same names as the Customer App's DEFAULT_ENCRYPTED_HEADERS.
  static const Set<String> defaultEncryptedHeaders = {
    'Authorization',
    'msisdn',
    'requestTime',
    'deviceId',
    'X-Risk-Signals',
  };

  final PayloadCrypto _crypto;
  final bool encryptHeaders;
  final Set<String> headerAllowlist;
  final Set<String> endpointAllowlist;

  /// Empty allowlist = encrypt everything; otherwise path-suffix match on the
  /// endpoint (query string excluded — HTTP header lookups are
  /// case-insensitive, but paths are matched exactly like the Customer App).
  bool shouldEncrypt(Uri url) {
    if (!AppConstants.ENCRYPTION_ENABLED) return false;
    if (endpointAllowlist.isEmpty) return true;
    final String path = _trimTrailingSlashes(url.path);
    return endpointAllowlist.any(
      (endpoint) => path.endsWith('/${_trimSlashes(endpoint)}'),
    );
  }

  /// Encrypts [plaintext] (the original JSON body bytes) and wraps it in the
  /// `{"data":"<encrypted>"}` envelope. Throws when the crypto layer is
  /// unavailable — the request must fail; plaintext is never sent.
  Future<Uint8List> encryptBody(Uint8List plaintext) async {
    final String encrypted = await _crypto.encrypt(plaintext);
    return Uint8List.fromList(utf8.encode(jsonEncode({'data': encrypted})));
  }

  /// Returns [headers] with every allowlisted header value replaced by its
  /// ciphertext (lookup case-insensitive, original casing preserved).
  /// Non-allowlisted headers pass through untouched.
  Future<Map<String, String>> encryptHeaderValues(
    Map<String, String> headers,
  ) async {
    if (!encryptHeaders) return headers;
    final Set<String> allowlisted =
        headerAllowlist.map((n) => n.toLowerCase()).toSet();
    final Map<String, String> out = {};
    for (final MapEntry<String, String> entry in headers.entries) {
      if (allowlisted.contains(entry.key.toLowerCase())) {
        out[entry.key] = await _crypto.encrypt(
          Uint8List.fromList(utf8.encode(entry.value)),
        );
      } else {
        out[entry.key] = entry.value;
      }
    }
    return out;
  }

  /// Decrypts a `{"data":"<encrypted>"}` response envelope back to the
  /// original JSON string. NEVER throws: a non-envelope body (error page,
  /// empty body, plain JSON — including a coincidental non-ciphertext "data"
  /// field) or a garbled blob falls back to [raw] unchanged, so downstream
  /// keeps its normal error handling.
  Future<String> decryptResponseBody(String raw) async {
    try {
      final dynamic decoded = jsonDecode(raw);
      final dynamic data = decoded is Map<String, dynamic> ? decoded['data'] : null;
      if (data is! String) return raw;
      return utf8.decode(await _crypto.decrypt(data));
    } catch (e) {
      if (kDebugMode) {
        print('====> EncryptionInterceptor: response not an envelope, passing through');
      }
      return raw;
    }
  }

  static String _trimTrailingSlashes(String s) =>
      s.replaceAll(RegExp(r'/+$'), '');

  static String _trimSlashes(String s) =>
      s.replaceAll(RegExp(r'^/+'), '').replaceAll(RegExp(r'/+$'), '');
}

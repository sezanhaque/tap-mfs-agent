import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../encrypted_query_payload.dart';
import '../encryption_interceptor.dart';

/// Dio plumbing for the application-layer AES-256-CBC payload encryption.
///
/// All crypto rules live in [EncryptionInterceptor] (shared, transport-agnostic,
/// unit-tested); this class only wires them into Dio's request/response lifecycle
/// — the position the Customer App's OkHttp `EncryptionInterceptor` occupies in
/// `NetworkModule.kt`.
///
/// Gate, evaluated first and applied to everything (allowlist-first, exactly as
/// in the Customer App):
/// ```
///   Platform.isAndroid           // the secure_transport channel is Android-only
///   && AppConstants.ENCRYPTION_ENABLED
///   && url path suffix is in AppConstants.API_ENCRYPTION_ALLOWLIST
/// ```
/// **Gate closed → the request passes through completely untouched**: plaintext
/// query, plaintext body, plaintext headers, and no decrypt attempt on the
/// response. The only exception is a GET carrying an [EncryptedQueryPayload]:
/// its params still have to reach the server, so they are written out as ordinary
/// plaintext query params (the payload is the ONLY place those params exist).
///
/// Gate open, on the request:
///  1. GET query — a payload in `options.extra[kEncryptedQueryExtra]` is
///     serialized + encrypted, ALL plaintext params are dropped and a single
///     `data=<ciphertext>` is set. Dio percent-encodes the Base64 (`+ / =` →
///     `%2B %2F %3D`), so the middleware recovers the exact blob after URL
///     decoding.
///  2. Body — replaced by the `{"data":"<ciphertext>"}` envelope.
///  3. Headers — allowlisted values replaced by their ciphertext.
///  4. `responseType` is forced to [ResponseType.plain] so [onResponse] can hand
///     the raw string to [EncryptionInterceptor.decryptResponseBody] and decode
///     afterwards.
///
/// Fail-closed: any crypto failure (missing native lib, unrecoverable key offset)
/// rejects the request with a [DioException] before a single byte is written.
/// Plaintext is never sent as a fallback.
///
/// Response side never throws: a non-envelope body (error page, empty body, plain
/// JSON while the server flag is off) passes through unchanged.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class PayloadEncryptionInterceptor extends Interceptor {
  PayloadEncryptionInterceptor({
    EncryptionInterceptor? encryption,
    @visibleForTesting bool? platformSupported,
  })  : _encryption = encryption ?? EncryptionInterceptor(),
        _platformSupported =
            platformSupported ?? (!kIsWeb && Platform.isAndroid);

  /// Marks the requests this interceptor transformed, so [onResponse] only tries
  /// to decrypt responses whose request was actually encrypted.
  static const String _encryptedFlag = 'payloadEncryptionApplied';

  /// Remembers the caller's original [ResponseType] across the forced switch to
  /// [ResponseType.plain], so [onResponse] can hand back the shape the caller
  /// expected (decoded JSON by default, raw string when they asked for plain).
  static const String _originalResponseType = 'payloadEncryptionResponseType';

  final EncryptionInterceptor _encryption;

  /// Android-only: the `secure_transport` MethodChannel is not registered
  /// elsewhere, so iOS/web keep the plaintext path they have today. Overridable
  /// in tests, which run on the host platform.
  final bool _platformSupported;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final Object? rawPayload = options.extra[kEncryptedQueryExtra];
    final EncryptedQueryPayload? payload =
        rawPayload is EncryptedQueryPayload ? rawPayload : null;

    if (!_platformSupported || !_encryption.shouldEncrypt(options.uri)) {
      // Endpoint not allowlisted (or encryption off / unsupported platform):
      // fully untouched. A typed query payload still has to become real params,
      // otherwise the request would go out with none at all.
      if (payload != null) {
        options.queryParameters = payload.toJson();
      }
      handler.next(options);
      return;
    }

    try {
      if (payload != null) {
        // Replacing the whole map drops every plaintext param — the analog of
        // the Customer App's `url.newBuilder().query(null)`.
        options.queryParameters = {
          'data': await _encryption.encryptQueryBlob(payload),
        };
      }

      if (_hasBody(options)) {
        options.data = await _encryption.encryptBodyEnvelope(options.data);
      }

      options.headers = await _encryption.encryptHeaderValues(
        options.headers.map((k, v) => MapEntry(k, v?.toString() ?? '')),
      );

      // Raw string in, so decryptResponseBody() can be reused verbatim.
      options.extra[_originalResponseType] = options.responseType;
      options.responseType = ResponseType.plain;
      options.extra[_encryptedFlag] = true;

      handler.next(options);
    } catch (e, stackTrace) {
      // Fail-closed: the request never reaches the socket.
      if (kDebugMode) {
        print('====> PayloadEncryption: encryption failed, request aborted: $e');
      }
      handler.reject(
        DioException(
          requestOptions: options,
          error: e,
          stackTrace: stackTrace,
          type: DioExceptionType.unknown,
          message: 'payload encryption failed; request not sent',
        ),
        true,
      );
    }
  }

  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    if (response.requestOptions.extra[_encryptedFlag] != true) {
      handler.next(response);
      return;
    }

    final dynamic data = response.data;
    if (data is! String || data.isEmpty) {
      handler.next(response);
      return;
    }

    // Never throws — a non-envelope body comes back unchanged.
    final String decrypted = await _encryption.decryptResponseBody(data);
    response.data = _tryDecode(decrypted, response.requestOptions);
    handler.next(response);
  }

  /// Restores the decoding Dio would have done had we not forced
  /// [ResponseType.plain]: JSON becomes a Map/List. A caller who explicitly asked
  /// for [ResponseType.plain] keeps its string.
  static dynamic _tryDecode(String body, RequestOptions options) {
    if (options.extra[_originalResponseType] == ResponseType.plain) return body;
    try {
      return jsonDecode(body);
    } catch (_) {
      return body;
    }
  }

  static bool _hasBody(RequestOptions options) {
    final dynamic data = options.data;
    if (data == null) return false;
    if (data is String) return data.isNotEmpty;
    if (data is Map) return true;
    if (data is List) return true;
    // FormData / streams are not encrypted (multipart uploads stay plaintext).
    return false;
  }
}

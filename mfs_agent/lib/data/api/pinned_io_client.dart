import 'dart:async';
import 'dart:io' as io;
import 'dart:typed_data';

// GetConnect internals: IClient is not exported from package:get/get.dart, and
// the send() plumbing below is a trimmed adaptation of get's HttpRequestImpl
// (lib/get_connect/http/src/http/io/http_request_io.dart). Coupled to get 4.7.2 —
// re-check these imports and the send() shape when upgrading the get package.
import 'package:get/get_connect/http/src/exceptions/exceptions.dart';
import 'package:get/get_connect/http/src/http/interface/request_base.dart';
import 'package:get/get_connect/http/src/http/io/http_request_io.dart'
    show IOHttpResponse;
import 'package:get/get_connect/http/src/http/utils/body_decoder.dart';
import 'package:get/get_connect/http/src/request/request.dart';
import 'package:get/get_connect/http/src/response/response.dart';

import '../security/certificate_pin_verifier.dart';
import 'encryption_interceptor.dart';

/// A `dart:io` [IClient] with Level 1 leaf-SPKI pinning and transparent
/// application-layer payload encryption.
///
/// Why this exists: GetConnect's stock `HttpRequestImpl` hardcodes
/// `badCertificateCallback` and exposes no certificate hook — and dart:io's
/// `badCertificateCallback` only ever fires for INVALID certificates, so a
/// valid CA-signed cert from an interception proxy would never be seen there.
/// The pin must be checked post-handshake instead.
///
/// How: `HttpClient.connectionFactory` builds the socket ourselves. For https,
/// `SecureSocket.startConnect` performs the full platform chain validation
/// (trust anchors, expiry, hostname) during the handshake — nothing is
/// weakened — then, before a single HTTP byte is written (so the bearer token
/// never reaches an unpinned server), the peer certificate is verified against
/// the native pin table via [CertificatePinVerifier]. Mismatch destroys the
/// socket and fails the request. This mirrors the Customer App's
/// `PinnedTrustManager` delegate-then-pin order.
///
/// Payload encryption ([EncryptionInterceptor]): applied inside [send] — the
/// Flutter analog of the Customer App's OkHttp interceptor placement, AFTER
/// the ApiClient request modifiers (so it encrypts the final headers + body)
/// and at the last hop before the wire (so what goes out is ciphertext).
/// Allowlisted endpoints get the full treatment; everything else passes
/// through fully untouched. See `encryption_interceptor.dart` for the rules.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class PinnedIoClient extends IClient {
  PinnedIoClient(this._verifier) {
    _httpClient = io.HttpClient()
      ..connectionFactory = (Uri uri, String? proxyHost, int? proxyPort) async {
        if (proxyHost != null) {
          // ApiClient sets no proxy; tunneling through one would bypass the
          // pin path, so refuse rather than silently downgrade.
          throw UnsupportedError('proxy connections are not supported');
        }
        if (uri.scheme != 'https') {
          return io.Socket.startConnect(uri.host, uri.port);
        }
        // Platform chain validation happens INSIDE the TLS handshake here.
        final task = await io.SecureSocket.startConnect(uri.host, uri.port);
        final pinned = task.socket.then((socket) async {
          final cert = socket.peerCertificate;
          final ok = cert != null && await _verifier.verify(cert);
          if (!ok) {
            socket.destroy();
            throw const io.TlsException(
                'certificate not trusted for this application');
          }
          return socket;
        });
        return io.ConnectionTask.fromSocket(pinned, task.cancel);
      };
  }

  final CertificatePinVerifier _verifier;
  final EncryptionInterceptor _encryption = EncryptionInterceptor();
  io.HttpClient? _httpClient;

  @override
  Future<Response<T>> send<T>(Request<T> request) async {
    var stream = request.bodyBytes.asBroadcastStream();
    io.HttpClientRequest? ioRequest;
    try {
      // --- Application-layer payload encryption (allowlisted endpoints) ---
      // Endpoint not allowlisted → fully untouched: plaintext headers + body,
      // response passed through with no decrypt attempt.
      final bool encrypt = _encryption.shouldEncrypt(request.url);
      Map<String, String> sendHeaders = request.headers;
      Uint8List? encryptedBody;
      if (encrypt) {
        // Encrypt body (methods that carry one; GET/no-body falls through).
        // A crypto failure throws BEFORE the socket is written — the request
        // fails through the normal error path; plaintext is never sent.
        final Uint8List plaintext = await _collectBytes(stream);
        if (plaintext.isNotEmpty) {
          encryptedBody = await _encryption.encryptBody(plaintext);
        }
        // Encrypt allowlisted header values.
        sendHeaders = await _encryption.encryptHeaderValues(request.headers);
        if (encryptedBody != null) {
          // GetConnect bakes the ORIGINAL body's content-length into the
          // headers map (get/http.dart); dropping it lets the contentLength
          // set below (the envelope's true size) reach the wire un-overridden.
          sendHeaders = Map.of(sendHeaders)
            ..removeWhere((k, _) => k.toLowerCase() == 'content-length');
        }
      }

      _httpClient!.connectionTimeout = timeout;
      ioRequest = (await _httpClient!.openUrl(request.method, request.url))
        ..followRedirects = request.followRedirects
        ..persistentConnection = request.persistentConnection
        ..maxRedirects = request.maxRedirects
        ..contentLength =
            encryptedBody?.length ?? request.contentLength ?? -1;
      sendHeaders.forEach(ioRequest.headers.set);

      final Future<dynamic> sendFuture = encryptedBody == null
          ? stream.pipe(ioRequest)
          : (ioRequest..add(encryptedBody)).close();

      var response = timeout == null
          ? await sendFuture as io.HttpClientResponse
          : await sendFuture.timeout(timeout!) as io.HttpClientResponse;

      var headers = <String, String>{};
      response.headers.forEach((key, values) {
        headers[key] = values.join(',');
      });

      final bodyBytes = (response);

      final interceptionResponse = await request.responseInterceptor
          ?.call(request, T, IOHttpResponse(response: response));
      if (interceptionResponse != null) return interceptionResponse;

      final rawStringBody = await bodyBytesToString(bodyBytes, headers);

      // Decrypt response (never throws — a non-envelope body falls back raw).
      final stringBody = encrypt
          ? await _encryption.decryptResponseBody(rawStringBody)
          : rawStringBody;

      final body = bodyDecoded<T>(
        request,
        stringBody,
        response.headers.contentType?.mimeType,
      );

      return Response(
        headers: headers,
        request: request,
        statusCode: response.statusCode,
        statusText: response.reasonPhrase,
        bodyBytes: bodyBytes,
        body: body,
        bodyString: stringBody,
      );
    } on TimeoutException catch (_) {
      ioRequest?.abort();
      rethrow;
    } on io.HttpException catch (error) {
      throw GetHttpException(error.message, error.uri);
    }
  }

  /// Drains [stream] into a single byte buffer (the request body is a
  /// broadcast stream, consumed exactly once — either here for encryption or
  /// by the pipe below for plaintext sends).
  static Future<Uint8List> _collectBytes(Stream<List<int>> stream) async {
    final builder = BytesBuilder(copy: false);
    await for (final List<int> chunk in stream) {
      builder.add(chunk);
    }
    return builder.takeBytes();
  }

  @override
  void close() {
    if (_httpClient != null) {
      _httpClient!.close(force: true);
      _httpClient = null;
    }
  }
}

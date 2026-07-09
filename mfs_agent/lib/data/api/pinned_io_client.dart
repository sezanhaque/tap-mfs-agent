import 'dart:async';
import 'dart:io' as io;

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

/// A `dart:io` [IClient] with Level 1 leaf-SPKI pinning.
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
  io.HttpClient? _httpClient;

  @override
  Future<Response<T>> send<T>(Request<T> request) async {
    var stream = request.bodyBytes.asBroadcastStream();
    io.HttpClientRequest? ioRequest;
    try {
      _httpClient!.connectionTimeout = timeout;
      ioRequest = (await _httpClient!.openUrl(request.method, request.url))
        ..followRedirects = request.followRedirects
        ..persistentConnection = request.persistentConnection
        ..maxRedirects = request.maxRedirects
        ..contentLength = request.contentLength ?? -1;
      request.headers.forEach(ioRequest.headers.set);

      var response = timeout == null
          ? await stream.pipe(ioRequest) as io.HttpClientResponse
          : await stream.pipe(ioRequest).timeout(timeout!)
              as io.HttpClientResponse;

      var headers = <String, String>{};
      response.headers.forEach((key, values) {
        headers[key] = values.join(',');
      });

      final bodyBytes = (response);

      final interceptionResponse = await request.responseInterceptor
          ?.call(request, T, IOHttpResponse(response: response));
      if (interceptionResponse != null) return interceptionResponse;

      final stringBody = await bodyBytesToString(bodyBytes, headers);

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

  @override
  void close() {
    if (_httpClient != null) {
      _httpClient!.close(force: true);
      _httpClient = null;
    }
  }
}

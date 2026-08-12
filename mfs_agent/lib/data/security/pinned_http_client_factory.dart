import 'dart:io' as io;

import 'certificate_pin_verifier.dart';

/// Builds the `dart:io` [io.HttpClient] that Dio's `IOHttpClientAdapter` uses,
/// with Level 1 leaf-SPKI pinning wired into the socket factory.
///
/// Why a connection factory and not Dio's `validateCertificate` hook: that hook
/// is **synchronous**, while [CertificatePinVerifier.verify] is an async
/// MethodChannel round trip to Kotlin. And `badCertificateCallback` is no help
/// either — dart:io only fires it for INVALID certificates, so a valid CA-signed
/// cert from an interception proxy would never reach it. The pin must be checked
/// post-handshake instead.
///
/// How: `HttpClient.connectionFactory` builds the socket ourselves. For https,
/// `SecureSocket.startConnect` performs the full platform chain validation
/// (trust anchors, expiry, hostname) during the handshake — nothing is weakened
/// — then, before a single HTTP byte is written (so the bearer token never
/// reaches an unpinned server), the peer certificate is verified against the
/// native pin table. Mismatch destroys the socket and fails the request. This
/// mirrors the Customer App's `PinnedTrustManager` delegate-then-pin order.
///
/// Lifted verbatim from the previous `PinnedIoClient` (a GetConnect `IClient`
/// subclass) when the transport moved to Dio; the pinning behaviour is
/// unchanged.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
io.HttpClient createPinnedHttpClient(CertificatePinVerifier verifier) {
  return io.HttpClient()
    ..connectionFactory = (Uri uri, String? proxyHost, int? proxyPort) async {
      if (proxyHost != null) {
        // ApiClient sets no proxy; tunneling through one would bypass the pin
        // path, so refuse rather than silently downgrade.
        throw UnsupportedError('proxy connections are not supported');
      }
      if (uri.scheme != 'https') {
        return io.Socket.startConnect(uri.host, uri.port);
      }
      // Platform chain validation happens INSIDE the TLS handshake here.
      final io.ConnectionTask<io.SecureSocket> task =
          await io.SecureSocket.startConnect(uri.host, uri.port);
      final Future<io.SecureSocket> pinned = task.socket.then((socket) async {
        final io.X509Certificate? cert = socket.peerCertificate;
        final bool ok = cert != null && await verifier.verify(cert);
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

import 'dart:async';

import 'package:http/http.dart' as http;

/// Active internet-reachability probe.
///
/// Mirrors the Customer App's `InternetReachabilityChecker`: races neutral,
/// high-availability captive-portal-detection endpoints and succeeds on the
/// first 2xx (the endpoints return 204). A redirect/login page (3xx) or any
/// error/timeout is treated as OFFLINE — that is how captive portals and dead
/// upstreams are caught. It NEVER probes our own backend.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class ReachabilityProbe {
  /// Neutral generate_204 endpoints (Google + Cloudflare).
  static const List<String> _endpoints = [
    'https://clients3.google.com/generate_204',
    'https://cp.cloudflare.com/generate_204',
  ];

  static const Duration _timeout = Duration(seconds: 2);

  const ReachabilityProbe();

  /// True only when a probe confirms real internet (2xx).
  Future<bool> isReachable() async {
    final completer = Completer<bool>();
    var pending = _endpoints.length;

    for (final url in _endpoints) {
      _probe(url).then((ok) {
        if (ok) {
          if (!completer.isCompleted) completer.complete(true);
        } else {
          pending--;
          if (pending == 0 && !completer.isCompleted) {
            completer.complete(false);
          }
        }
      });
    }

    // Outer guard so a hung socket can't keep the gate spinning.
    return completer.future
        .timeout(_timeout + const Duration(milliseconds: 250), onTimeout: () => false);
  }

  Future<bool> _probe(String url) async {
    final client = http.Client();
    try {
      // Manual redirect handling: a captive portal answers 3xx, which must read
      // as OFFLINE. http.Request lets us disable redirect following.
      final request = http.Request('GET', Uri.parse(url))
        ..followRedirects = false;
      final streamed = await client.send(request).timeout(_timeout);
      // Drain to free the socket; we only care about the status code.
      unawaited(streamed.stream.drain<void>().catchError((_) {}));
      return streamed.statusCode >= 200 && streamed.statusCode < 300;
    } catch (_) {
      return false;
    } finally {
      client.close();
    }
  }
}

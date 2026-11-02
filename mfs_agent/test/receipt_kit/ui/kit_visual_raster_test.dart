import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:agentapp/receipt_kit/ui/kit_visual.dart';
import 'package:agentapp/receipt_kit/ui/kit_visual_raster.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a hanging server times out and the client connection is closed', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final closed = Completer<void>();
    server.listen((request) async {
      // Never answer; the socket ends when the client closes its side.
      final socket = await request.response.detachSocket(writeHeaders: false);
      socket.listen((_) {}, onDone: closed.complete, onError: (_) {});
    });

    await expectLater(
      fetchKitNetworkBytes(
        Uri.parse('http://127.0.0.1:${server.port}/logo.png'),
        const Duration(milliseconds: 100),
      ),
      throwsA(isA<TimeoutException>()),
    );
    await closed.future.timeout(const Duration(seconds: 5));
  });

  test('a failing fetch resolves to null, no exception escapes', () async {
    final image = await rasterizeKitVisual(
      const KitVisual.network(url: 'https://example.invalid/l.png', size: 10),
      maxWidth: 100,
      maxHeight: 50,
      fetchNetwork: (uri, timeout) => Future<Uint8List>.error(StateError('x')),
    );
    expect(image, isNull);
  });

  test('a timeout from the fetcher resolves to null', () async {
    final image = await rasterizeKitVisual(
      const KitVisual.network(url: 'https://example.invalid/l.png', size: 10),
      maxWidth: 100,
      maxHeight: 50,
      fetchNetwork: (uri, timeout) =>
          Future<Uint8List>.error(TimeoutException('slow')),
    );
    expect(image, isNull);
  });
}

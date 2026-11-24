import 'dart:typed_data';

import 'package:agentapp/receipt_kit/ui/kit_offscreen_capture.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _picture = SizedBox(key: ValueKey('picture'), width: 50, height: 20);

/// The picture, wherever it sits in the tree (it is offscreen).
final _inTree = find.byKey(const ValueKey('picture'), skipOffstage: false);

Future<OverlayState> _overlay(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SizedBox())));
  return tester.state<OverlayState>(find.byType(Overlay).first);
}

Future<Uint8List?> _capture(OverlayState overlay, CapturePng capture) =>
    captureOffscreenPng(overlay, _picture, width: 50, capture: capture);

/// The two frames the capture waits for.
Future<void> _frames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('mounts the picture while capturing and removes it after', (
    tester,
  ) async {
    final overlay = await _overlay(tester);
    final bytes = Uint8List.fromList([1, 2, 3]);
    var seen = false;
    Color? received;

    // The callback runs inside `pump`, where `expect` is not allowed.
    final result = _capture(overlay, (key, {background}) async {
      seen = _inTree.evaluate().isNotEmpty && key.currentContext != null;
      received = background;
      return bytes;
    });
    await _frames(tester);

    expect(await result, bytes);
    expect(seen, isTrue);
    expect(received, Colors.white);
    await tester.pump();
    expect(_inTree, findsNothing);
  });

  testWidgets('removes the picture when the capture throws', (tester) async {
    final overlay = await _overlay(tester);
    var seen = false;

    final result = expectLater(
      _capture(overlay, (key, {background}) async {
        seen = _inTree.evaluate().isNotEmpty;
        throw StateError('boom');
      }),
      throwsA(isA<StateError>().having((e) => e.message, 'message', 'boom')),
    );
    await _frames(tester);
    await result;

    expect(seen, isTrue);
    await tester.pump();
    expect(_inTree, findsNothing);
  });

  testWidgets('a capture that finds no boundary throws and cleans up', (
    tester,
  ) async {
    final overlay = await _overlay(tester);

    final result = expectLater(
      _capture(overlay, (key, {background}) async => null),
      throwsStateError,
    );
    await _frames(tester);
    await result;

    await tester.pump();
    expect(_inTree, findsNothing);
  });

  testWidgets('returns null without capturing when the overlay is gone', (
    tester,
  ) async {
    final overlay = await _overlay(tester);
    var captured = false;

    final result = _capture(overlay, (key, {background}) async {
      captured = true;
      return Uint8List(0);
    });
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    await tester.pump();

    expect(await result, isNull);
    expect(captured, isFalse);
  });

  testWidgets('captures a real PNG with the default capture', (tester) async {
    final overlay = await _overlay(tester);

    final result = captureOffscreenPng(overlay, _picture, width: 50);
    await _frames(tester);
    final bytes = await tester.runAsync(() => result);

    expect(bytes!.take(4), [0x89, 0x50, 0x4E, 0x47]);
    await tester.pump();
    expect(_inTree, findsNothing);
  });
}

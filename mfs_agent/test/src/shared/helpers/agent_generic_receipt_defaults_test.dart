import 'dart:async';
import 'dart:typed_data';

import 'package:agentapp/receipt_kit/receipt/receipt.dart';
import 'package:agentapp/receipt_kit/ui/kit_visual.dart';
import 'package:agentapp/src/shared/helpers/agent_generic_receipt_defaults.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _receipt = GenericReceipt(
  title: 'Cash Out',
  rows: [],
  txIdLabel: 'Transaction ID',
  txId: 'TRX1',
);

final _png = Uint8List.fromList([1, 2, 3]);

void main() {
  late List<Widget> pictures;
  late List<double> widths;

  Future<Uint8List?> capture(
    OverlayState overlay,
    Widget picture, {
    required double width,
  }) async {
    pictures.add(picture);
    widths.add(width);
    return _png;
  }

  setUp(() {
    pictures = [];
    widths = [];
  });

  Future<OverlayState> pumpOverlay(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    return tester.state<OverlayState>(find.byType(Overlay));
  }

  test('there is no capture without a root overlay', () async {
    expect(await agentCaptureGenericReceipt(_receipt), isNull);
  });

  testWidgets('warms the Tap logo, then captures the picture', (tester) async {
    final overlay = await pumpOverlay(tester);
    final warmed = <KitVisual>[];

    final png = await agentCaptureGenericReceipt(
      _receipt,
      overlay: overlay,
      precache: (visual, {required context}) async => warmed.add(visual),
      capture: capture,
    );

    expect(png, _png);
    final picture = pictures.single as GenericReceiptImage;
    expect(picture.receipt, _receipt);
    expect(warmed, [picture.tapLogo]);
    expect(widths, [GenericReceiptImage.width]);
  });

  testWidgets('a failed warm-up still captures', (tester) async {
    final overlay = await pumpOverlay(tester);

    final png = await agentCaptureGenericReceipt(
      _receipt,
      overlay: overlay,
      precache: (_, {required context}) => Future.error(StateError('x')),
      capture: capture,
    );

    expect(png, _png);
  });

  testWidgets('a slow warm-up is cut off after 3 seconds', (tester) async {
    final overlay = await pumpOverlay(tester);

    final result = agentCaptureGenericReceipt(
      _receipt,
      overlay: overlay,
      precache: (_, {required context}) => Completer<void>().future,
      capture: capture,
    );
    await tester.pump(const Duration(seconds: 2));
    expect(pictures, isEmpty);
    await tester.pump(const Duration(seconds: 2));

    expect(await result, _png);
  });
}

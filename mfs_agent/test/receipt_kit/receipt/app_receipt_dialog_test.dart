import 'dart:typed_data';

import 'package:agentapp/receipt_kit/receipt/receipt.dart';
import 'package:agentapp/receipt_kit/ui/kit_visual.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _strings = ReceiptStrings(
  close: 'Close',
  save: 'Save',
  share: 'Share',
  print: 'Print',
  savedToGallery: 'Saved',
  saveFailed: 'Save failed',
  shareFailed: 'Share failed',
  permissionDenied: '',
  notEnoughStorage: '',
  openSettings: '',
  genericError: 'Could not load',
  retry: 'Retry',
);

const _data = ReceiptData(
  sections: [
    ReceiptSection(
      title: 'Payment',
      rows: [ReceiptRow(label: 'Id', value: 'X1')],
    ),
  ],
);

class _Calls {
  final saves = <(Uint8List, String)>[];
  final messages = <String>[];
  var printed = 0;

  ReceiptDialogConfig config({bool print = false}) => ReceiptDialogConfig(
    branding: const ReceiptBrandingConfig(
      title: 'Money Receipt',
      footerText: 'footer',
      ussdCode: '',
      tapLogo: KitVisual.asset(path: 'assets/image/tap_logo_old.png', size: 56),
      paidStamp: KitVisual.asset(path: 'assets/image/paid_logo.png', size: 56),
      showStamp: false,
    ),
    actions: ResolvedReceiptActionsConfig(
      save: true,
      share: false,
      print: print,
    ),
    strings: _strings,
    fileNameBase: 'TAP_Receipt_X1',
    onPrint: () => printed++,
    ports: ReceiptPorts(
      saveImage: (png, {required fileName}) async {
        saves.add((png, fileName));
        return ReceiptExportOutcome.success;
      },
      shareImage: (png, {required fileName, text, origin}) async =>
          ReceiptExportOutcome.success,
      showMessage: (message, {required kind, actionLabel, onAction}) =>
          messages.add(message),
      openSettings: () async {},
      haptic: () async {},
    ),
  );
}

Future<void> _pump(
  WidgetTester tester,
  ReceiptSource source,
  _Calls calls, {
  bool print = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: AppReceiptDialog(
          source: source,
          config: calls.config(print: print),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('Save captures the paper as a PNG and hands it to the port', (
    tester,
  ) async {
    final calls = _Calls();
    await _pump(tester, const ReceiptSource.ready(_data), calls);

    await tester.tap(find.text('Save'));
    for (var i = 0; i < 10 && calls.saves.isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }

    expect(calls.saves, hasLength(1));
    // PNG signature, and the cubit's timestamped name.
    expect(calls.saves.single.$1.take(4), [0x89, 0x50, 0x4E, 0x47]);
    expect(calls.saves.single.$2, startsWith('TAP_Receipt_X1_'));
    expect(calls.messages, ['Saved']);
  });

  testWidgets('Print shows only when enabled and reaches onPrint', (
    tester,
  ) async {
    final calls = _Calls();
    await _pump(tester, const ReceiptSource.ready(_data), calls);
    expect(find.text('Print'), findsNothing);

    await _pump(tester, const ReceiptSource.ready(_data), calls, print: true);
    await tester.tap(find.text('Print'));
    expect(calls.printed, 1);
  });

  testWidgets('a loader that answers null shows the error, Retry loads', (
    tester,
  ) async {
    final calls = _Calls();
    var attempts = 0;
    await _pump(
      tester,
      ReceiptSource.loader(() async => ++attempts == 1 ? null : _data),
      calls,
    );
    await tester.pump();
    expect(find.text('Could not load'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Could not load'), findsNothing);
    expect(find.text('Payment'), findsOneWidget);
  });
}

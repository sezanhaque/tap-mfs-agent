import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:agentapp/receipt_kit/core/receipt/receipt_data.dart';
import 'package:agentapp/receipt_kit/receipt/app_receipt_branding_config.dart';
import 'package:agentapp/receipt_kit/receipt/widgets/app_receipt_paper.dart';
import 'package:agentapp/receipt_kit/ui/kit_visual.dart';

import '../../support/pixel_capture.dart';

const _branding = ReceiptBrandingConfig(
  title: 'Money Receipt',
  footerText: 'This receipt has been generated electronically',
  ussdCode: '*733#',
  tapLogo: KitVisual.asset(path: 'assets/image/tap_logo_old.png', size: 56),
  paidStamp: KitVisual.asset(path: 'assets/image/paid_logo.png', size: 56),
);

const _data = ReceiptData(
  sections: [
    ReceiptSection(
      title: 'Billing Information',
      rows: [
        ReceiptRow(label: 'Customer Name', value: 'MD. SODRUL  AMIN'),
        ReceiptRow(label: 'Bill No', value: '102541265521'),
        ReceiptRow(label: 'Empty', value: ''),
      ],
    ),
    ReceiptSection(
      title: 'Payment Information',
      rows: [
        ReceiptRow(label: 'Transaction ID', value: 'DESCQ0MD4HUQMHC'),
        ReceiptRow(
          label: 'A very long label that wraps onto more than one line',
          value:
              'And an even longer value that must wrap inside the right column '
              'without ever overflowing the dashed box',
        ),
      ],
    ),
  ],
);

Future<Uint8List> _render(
  WidgetTester tester, {
  required ThemeData theme,
  required double textScale,
}) async {
  final key = GlobalKey();
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(
          body: SingleChildScrollView(
            child: RepaintBoundary(
              key: key,
              child: const AppReceiptPaper(data: _data, branding: _branding),
            ),
          ),
        ),
      ),
    ),
  );
  // Let the asset logos decode.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 300)),
  );
  await tester.pump();
  return captureRgba(tester, key);
}

void main() {
  final light = ThemeData(useMaterial3: true);

  testWidgets('renders every row, a dash for an empty value, and the chrome', (
    tester,
  ) async {
    await _render(tester, theme: light, textScale: 1);
    expect(find.text('Money Receipt'), findsOneWidget);
    expect(find.text('Billing Information'), findsOneWidget);
    expect(find.text('MD. SODRUL  AMIN'), findsOneWidget);
    expect(find.text('-'), findsOneWidget);
    expect(find.text('*733#'), findsOneWidget);
    expect(
      find.text('This receipt has been generated electronically'),
      findsOneWidget,
    );
  });

  testWidgets('is pixel-identical under a large system font', (tester) async {
    final normal = await _render(tester, theme: light, textScale: 1);
    final large = await _render(tester, theme: light, textScale: 2);
    expect(normal.any((b) => b != 0xFF), isTrue);
    expect(large, orderedEquals(normal));
  });

  testWidgets('is pixel-identical in dark mode', (tester) async {
    final lightPixels = await _render(tester, theme: light, textScale: 1);
    final darkPixels = await _render(
      tester,
      theme: ThemeData.dark(
        useMaterial3: true,
      ).copyWith(textTheme: light.textTheme),
      textScale: 1,
    );
    expect(darkPixels, orderedEquals(lightPixels));
  });
}

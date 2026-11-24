import 'dart:typed_data';

import 'package:agentapp/receipt_kit/receipt/receipt.dart';
import 'package:agentapp/receipt_kit/ui/kit_visual.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/pixel_capture.dart';

const _logo = KitVisual.asset(path: 'assets/image/tap_logo_old.png', size: 40);

GenericReceipt _receipt({
  String name = 'Rahim Uddin',
  String number = '01711000000',
  String txId = 'DESCQ0MD4HUQMHC',
  List<ReceiptRow> rows = const [
    ReceiptRow(label: 'Time', value: '10 Jan 2026, 10:30'),
    ReceiptRow(label: 'Amount', value: '৳ 1,000'),
    ReceiptRow(label: 'Note', value: ''),
  ],
}) => GenericReceipt(
  title: 'Cash Out',
  partyName: name,
  partyNumber: number,
  rows: rows,
  txIdLabel: 'Transaction ID',
  txId: txId,
);

Widget _app(
  GenericReceipt receipt, {
  ThemeData? theme,
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
  Key? key,
}) => MaterialApp(
  theme: theme,
  home: Directionality(
    textDirection: direction,
    child: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: Scaffold(
        body: SingleChildScrollView(
          child: RepaintBoundary(
            key: key,
            child: GenericReceiptImage(receipt: receipt, tapLogo: _logo),
          ),
        ),
      ),
    ),
  ),
);

Future<void> _settle(WidgetTester tester) async {
  // Let the asset logo decode.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 300)),
  );
  await tester.pump();
}

Future<Uint8List> _pixels(
  WidgetTester tester,
  GenericReceipt receipt, {
  ThemeData? theme,
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
}) async {
  final key = GlobalKey();
  await tester.pumpWidget(
    _app(
      receipt,
      theme: theme,
      textScale: textScale,
      direction: direction,
      key: key,
    ),
  );
  await _settle(tester);
  return captureRgba(tester, key);
}

double _top(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text)).dy;

void main() {
  testWidgets('shows title, party, rows in order and the transaction ID below '
      'them', (tester) async {
    await tester.pumpWidget(_app(_receipt()));

    expect(find.text('Cash Out'), findsOneWidget);
    expect(find.text('Rahim Uddin'), findsOneWidget);
    expect(find.text('01711000000'), findsOneWidget);
    expect(find.text('R'), findsOneWidget);

    final ys = [
      for (final t in ['Time', 'Amount', 'Note', 'Transaction ID'])
        _top(tester, t),
    ];
    expect(ys, orderedEquals([...ys]..sort()));
    expect(ys.toSet(), hasLength(4));
    expect(find.text('DESCQ0MD4HUQMHC'), findsOneWidget);
    expect(find.text('10 Jan 2026, 10:30'), findsOneWidget);
    expect(find.text('৳ 1,000'), findsOneWidget);
  });

  testWidgets('a blank row value and a blank transaction ID show a dash', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_receipt(txId: '')));
    expect(find.text('-'), findsNWidgets(2));
  });

  testWidgets('a number-only party is drawn once, with its initial', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_receipt(name: '', number: '01711000000')));
    expect(find.text('01711000000'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('no party card when the party is blank', (tester) async {
    await tester.pumpWidget(_app(_receipt(name: ' ', number: '')));
    expect(find.text('Rahim Uddin'), findsNothing);
    expect(find.text('R'), findsNothing);
    expect(find.text('Cash Out'), findsOneWidget);
  });

  testWidgets('the avatar initial is a whole character, upper-cased', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_receipt(name: 'আলম')));
    expect(find.text('আ'), findsOneWidget);
    await tester.pumpWidget(_app(_receipt(name: '😀 smile')));
    expect(find.text('😀'), findsOneWidget);
    await tester.pumpWidget(_app(_receipt(name: 'karim')));
    expect(find.text('K'), findsOneWidget);
  });

  testWidgets('long names, values and IDs wrap without overflow', (
    tester,
  ) async {
    final long = List.filled(12, 'verylongword').join(' ');
    await tester.pumpWidget(
      _app(
        _receipt(
          name: long,
          number: 'N' * 80,
          txId: 'T' * 120,
          rows: [ReceiptRow(label: long, value: 'V' * 120)],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('is pixel-identical under a large system font', (tester) async {
    final normal = await _pixels(tester, _receipt());
    final large = await _pixels(tester, _receipt(), textScale: 2);
    expect(normal.any((b) => b != 0xFF), isTrue);
    expect(large, orderedEquals(normal));
  });

  testWidgets('is pixel-identical in dark mode', (tester) async {
    final light = await _pixels(tester, _receipt());
    final dark = await _pixels(
      tester,
      _receipt(),
      theme: ThemeData.dark(useMaterial3: true),
    );
    expect(dark, orderedEquals(light));
  });

  testWidgets('is pixel-identical under a right-to-left locale', (
    tester,
  ) async {
    final ltr = await _pixels(tester, _receipt());
    final rtl = await _pixels(tester, _receipt(), direction: TextDirection.rtl);
    expect(rtl, orderedEquals(ltr));
  });
}

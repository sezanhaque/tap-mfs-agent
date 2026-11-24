import 'package:agentapp/src/features/statement/presentation/widgets/mini_statement_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import '../statement_test_app.dart';

void main() {
  Future<void> pumpTile(
    WidgetTester tester, {
    String date = '2024-03-15T15:05:00',
    String action = 'DEBIT',
    VoidCallback? onTap,
    Size size = const Size(400, 800),
    double textScale = 1,
  }) => pumpStatementApp(
    tester,
    Scaffold(
      body: MiniStatementTile(
        item: statementItem(date: date, action: action),
        onTap: onTap ?? () {},
      ),
    ),
    size: size,
    textScale: textScale,
  );

  testWidgets('shows type, counterparty, transaction id, amount and date', (
    tester,
  ) async {
    await pumpTile(tester);

    expect(find.text('BKASH'), findsOneWidget);
    expect(find.text('Rahim (01687407370)'), findsOneWidget);
    expect(find.text('Txn No: TX1'), findsOneWidget);
    expect(find.text('৳ 100.00'), findsOneWidget);
    expect(find.text('15/03/2024'), findsOneWidget);
    expect(
      find.text(DateFormat.jm().format(DateTime(2024, 3, 15, 15, 5))),
      findsOneWidget,
    );
  });

  testWidgets("today's date reads Today", (tester) async {
    await pumpTile(tester, date: DateTime.now().toIso8601String());

    expect(find.text('Today'), findsOneWidget);
    expect(find.text(DateFormat.jm().format(DateTime.now())), findsOneWidget);
  });

  testWidgets('an unparseable date shows the raw text and does not throw', (
    tester,
  ) async {
    await pumpTile(tester, date: 'yesterday-ish');

    expect(tester.takeException(), isNull);
    expect(find.text('yesterday-ish'), findsOneWidget);
  });

  testWidgets('a credit shows the sender', (tester) async {
    await pumpTile(tester, action: 'CREDIT');

    expect(find.text('Karim (01711111111)'), findsOneWidget);
  });

  testWidgets('a tap calls onTap', (tester) async {
    var taps = 0;
    await pumpTile(tester, onTap: () => taps++);

    await tester.tap(find.byType(MiniStatementTile));

    expect(taps, 1);
  });

  testWidgets('a narrow screen at 2x text does not overflow', (tester) async {
    await pumpTile(tester, size: const Size(320, 640), textScale: 2);

    expect(tester.takeException(), isNull);
  });
}

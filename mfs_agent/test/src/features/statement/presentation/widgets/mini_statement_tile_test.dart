import 'package:agentapp/src/features/statement/domain/entities/statement_item.dart';
import 'package:agentapp/src/features/statement/presentation/widgets/mini_statement_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import '../statement_test_app.dart';

void main() {
  Future<void> pumpTile(
    WidgetTester tester, {
    StatementItem? item,
    String date = '2024-03-15T15:05:00',
    VoidCallback? onTap,
    Size size = const Size(400, 800),
    double textScale = 1,
  }) => pumpStatementApp(
    tester,
    Scaffold(
      body: MiniStatementTile(
        item: item ?? statementItem(date: date),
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
    expect(find.text('Rahim (8801687407370)'), findsOneWidget);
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

  group('counterparty text', () {
    testWidgets('a debit shows the receiver name and number', (tester) async {
      await pumpTile(tester, item: statementItem());

      expect(find.text('Rahim (8801687407370)'), findsOneWidget);
    });

    testWidgets('a debit without a number shows the name alone', (
      tester,
    ) async {
      await pumpTile(tester, item: statementItem(receiverNumber: ''));

      expect(find.text('Rahim'), findsOneWidget);
    });

    testWidgets('a credit with a name shows the sender name alone', (
      tester,
    ) async {
      await pumpTile(tester, item: statementItem(action: 'CREDIT'));

      expect(find.text('Karim'), findsOneWidget);
      expect(find.textContaining('8801711111111'), findsNothing);
    });

    testWidgets('a credit with only a number shows it in brackets', (
      tester,
    ) async {
      await pumpTile(
        tester,
        item: statementItem(action: 'CREDIT', senderName: ''),
      );

      expect(find.text(' (8801711111111)'), findsOneWidget);
    });

    testWidgets('a credit with neither shows an empty line', (tester) async {
      await pumpTile(
        tester,
        item: statementItem(action: 'CREDIT', senderName: '', senderNumber: ''),
      );

      expect(tester.takeException(), isNull);
      expect(find.text(''), findsOneWidget);
    });
  });

  group('layout at 1x text', () {
    Future<void> pumpTwo(WidgetTester tester) => pumpStatementApp(
      tester,
      Scaffold(
        body: Column(
          children: [
            MiniStatementTile(
              item: statementItem(amount: 1, txCode: 'TX1'),
              onTap: () {},
            ),
            MiniStatementTile(
              item: statementItem(amount: 123456.78, txCode: 'TX2'),
              onTap: () {},
            ),
          ],
        ),
      ),
    );

    testWidgets('amounts and dates are flush right on every row', (
      tester,
    ) async {
      await pumpTwo(tester);

      // 400 px screen, 20 px right padding.
      expect(tester.getRect(find.text('৳ 1.00')).right, 380);
      expect(tester.getRect(find.text('৳ 123456.78')).right, 380);
      for (final date in tester.widgetList<Text>(find.text('15/03/2024'))) {
        expect(tester.getRect(find.byWidget(date)).right, 380);
      }
    });

    testWidgets('the left column takes all the width the rest leaves', (
      tester,
    ) async {
      await pumpTwo(tester);

      for (final (txn, amount) in [('TX1', '৳ 1.00'), ('TX2', '৳ 123456.78')]) {
        final left = tester.getRect(
          find
              .ancestor(
                of: find.text('Txn No: $txn'),
                matching: find.byType(Column),
              )
              .first,
        );
        final right = tester.getRect(
          find
              .ancestor(of: find.text(amount), matching: find.byType(Column))
              .first,
        );
        // 20 padding + 40 icon + 2 x 10 gap.
        expect(left.left, 80);
        expect(left.right, right.left);
        expect(right.right, 380);
      }
    });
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

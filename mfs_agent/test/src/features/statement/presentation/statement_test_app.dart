import 'dart:convert';
import 'dart:io';

import 'package:agentapp/src/features/statement/domain/entities/statement_item.dart';
import 'package:agentapp/src/shared/helpers/agent_receipt_listener.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Map<String, String> _en() => (jsonDecode(
  File('assets/language/en.json').readAsStringSync(),
) as Map<String, dynamic>).map((k, v) => MapEntry(k, '$v'));

/// A phone-sized app with the real English strings. [textScale] and [size]
/// squeeze the layout; both reset when the test ends.
Future<void> pumpStatementApp(
  WidgetTester tester,
  Widget home, {
  Size size = const Size(400, 800),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    GetMaterialApp(
      translationsKeys: {'en_US': _en()},
      locale: const Locale('en', 'US'),
      navigatorObservers: [agentPageObserver],
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: home,
    ),
  );
}

StatementItem statementItem({
  String type = 'BKASH',
  String txCode = 'TX1',
  String date = '2024-03-15T15:05:00',
  String action = 'DEBIT',
  double amount = 100,
  bool isDownloadable = false,
  String receiverName = 'Rahim',
  String receiverNumber = '8801733333333',
  String senderName = 'Karim',
  String senderNumber = '8801711111111',
}) => StatementItem(
  transactionType: type,
  receiverName: receiverName,
  receiverNumber: receiverNumber,
  senderName: senderName,
  senderNumber: senderNumber,
  amount: amount,
  transactionDate: date,
  txCode: txCode,
  actionType: action,
  isDownloadable: isDownloadable,
);

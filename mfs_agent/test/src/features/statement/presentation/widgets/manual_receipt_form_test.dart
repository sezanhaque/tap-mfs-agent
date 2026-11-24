import 'dart:async';

import 'package:agentapp/data/api/api_result.dart';
import 'package:agentapp/receipt_kit/receipt/receipt.dart';
import 'package:agentapp/services/receipt_service.dart';
import 'package:agentapp/src/core/receipt/bloc/receipt_download_bloc.dart';
import 'package:agentapp/src/core/receipt/domain/receipt_repository.dart';
import 'package:agentapp/src/features/statement/presentation/widgets/manual_receipt_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import '../statement_test_app.dart';

class _Requests implements ReceiptRepository {
  final requests = <ReceiptRequest>[];

  @override
  Future<ApiResult<ReceiptData>> load(ReceiptRequest request) async {
    requests.add(request);
    return const ApiFailure(message: 'stop', statusCode: 406);
  }
}

void main() {
  late _Requests repo;

  setUp(() {
    repo = _Requests();
    Get.put<ReceiptDownloadBloc>(ReceiptDownloadBloc(repo), permanent: true);
  });

  tearDown(() {
    // Not awaited: the bloc lives in the test's fake-async zone.
    unawaited(Get.find<ReceiptDownloadBloc>().close());
    Get.reset();
  });

  final codes =
      ReceiptService.servicesList.expand((m) => m.values).toSet().toList()
        ..sort();

  Future<void> pumpForm(WidgetTester tester) =>
      pumpStatementApp(tester, const Scaffold(body: ManualReceiptForm()));

  testWidgets('submitting an empty form shows Required and requests nothing', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.tap(find.byIcon(Icons.download));
    await tester.pump();

    expect(find.text('Required'), findsNWidgets(2));
    expect(repo.requests, isEmpty);
  });

  testWidgets('the dropdown lists an implemented service', (tester) async {
    await pumpForm(tester);

    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();

    expect(find.text(codes.first), findsWidgets);
  });

  testWidgets('a chosen service and an ID request that receipt', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(codes.first).last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'TRX99');
    await tester.tap(find.byIcon(Icons.download));
    await tester.pump();
    await tester.pump();

    expect(repo.requests, hasLength(1));
    expect(repo.requests.single.transactionType, codes.first);
    expect(repo.requests.single.transactionId, 'TRX99');
  });
}

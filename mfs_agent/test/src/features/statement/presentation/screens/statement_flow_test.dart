import 'dart:async';
import 'dart:typed_data';

import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/data/api/api_result.dart';
import 'package:agentapp/receipt_kit/receipt/receipt.dart';
import 'package:agentapp/services/receipt_service.dart';
import 'package:agentapp/src/core/receipt/bloc/receipt_download_bloc.dart';
import 'package:agentapp/src/core/receipt/domain/receipt_repository.dart';
import 'package:agentapp/src/features/statement/data/repositories/statement_repository_impl.dart';
import 'package:agentapp/src/features/statement/domain/repositories/statement_repository.dart';
import 'package:agentapp/src/features/statement/presentation/screens/statement_screen.dart';
import 'package:agentapp/src/features/statement/presentation/widgets/mini_statement_tile.dart';
import 'package:agentapp/src/features/statement/presentation/widgets/statement_detail_sheet.dart';
import 'package:agentapp/src/shared/helpers/agent_receipt_listener.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import '../statement_test_app.dart';

class _FakeApi extends Fake implements ApiClient {
  _FakeApi(this.rows);

  final List<Map<String, dynamic>> rows;

  @override
  Future<Response<dynamic>> postData(
    String uri,
    dynamic body, {
    Map<String, dynamic>? query,
    String? contentType,
    Map<String, String>? headers,
    Function(dynamic)? decoder,
    Function(double)? uploadProgress,
  }) async => Response(statusCode: 200, body: {'statement': rows});
}

class _Receipts implements ReceiptRepository {
  final requests = <ReceiptRequest>[];

  @override
  Future<ApiResult<ReceiptData>> load(ReceiptRequest request) async {
    requests.add(request);
    return const ApiSuccess(
      ReceiptData(
        sections: [
          ReceiptSection(
            title: 'Payment',
            rows: [ReceiptRow(label: 'Id', value: 'X1')],
          ),
        ],
      ),
    );
  }
}

Map<String, dynamic> _row(String code, String type, {bool? isDownloadable}) => {
  'transactionType': type,
  'amount': 100,
  'transactionDate': '2024-03-15T15:05:00',
  'txCode': code,
  'senderNumber': '8801711111111',
  'receiverNumber': '8801687407370',
  'senderName': 'Karim',
  'receiverName': 'Rahim',
  'actionType': 'DEBIT',
  'isDownloadable': ?isDownloadable,
};

void main() {
  late _Receipts receipts;
  final captured = <GenericReceipt>[];
  final shared = <String>[];

  GenericReceiptShareBloc shareBloc() => GenericReceiptShareBloc(
    capture: (receipt) async {
      captured.add(receipt);
      return Uint8List.fromList([1]);
    },
    ports: ReceiptPorts(
      saveImage: (_, {required fileName}) async => ReceiptExportOutcome.failed,
      shareImage: (png, {required fileName, text, origin}) async {
        shared.add(fileName);
        return ReceiptExportOutcome.success;
      },
      showMessage: (_, {required kind, actionLabel, onAction}) {},
      openSettings: () async {},
      haptic: () async {},
    ),
    failedMessage: () => 'failed',
  );

  setUp(() {
    receipts = _Receipts();
    captured.clear();
    shared.clear();
  });

  tearDown(() {
    // Not awaited: the bloc lives in the test's fake-async zone.
    if (Get.isRegistered<ReceiptDownloadBloc>()) {
      unawaited(Get.find<ReceiptDownloadBloc>().close());
    }
    Get.reset();
  });

  /// The real screen, repository and blocs over a fake API; the first row's
  /// detail sheet is opened.
  Future<void> openRow(WidgetTester tester, Map<String, dynamic> row) async {
    Get.put<StatementRepository>(
      StatementRepositoryImpl(
        _FakeApi([row]),
        isListed: ReceiptService.isServiceValueImplemented,
      ),
    );
    final bloc = Get.put<ReceiptDownloadBloc>(
      ReceiptDownloadBloc(receipts),
      permanent: true,
    );
    await pumpStatementApp(
      tester,
      AgentReceiptListener(
        bloc: bloc,
        child: StatementScreen(createShareBloc: shareBloc),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.tap(find.byType(MiniStatementTile));
    await tester.pumpAndSettle();
    expect(find.byType(StatementDetailSheet), findsOneWidget);
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('a listed row: View Receipt opens the dialog over the sheet, '
      'closing it returns to the sheet', (tester) async {
    await openRow(tester, _row('TX1', 'DPDCPR'));

    await tester.tap(find.text('View Receipt'));
    await settle(tester);

    expect(receipts.requests.single.transactionId, 'TX1');
    expect(receipts.requests.single.transactionType, 'DPDCPR');
    expect(find.byType(AppReceiptDialog), findsOneWidget);
    expect(find.byType(StatementDetailSheet), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(AppReceiptDialog),
        matching: find.text('Close'),
      ),
    );
    await settle(tester);

    expect(find.byType(AppReceiptDialog), findsNothing);
    expect(find.byType(StatementDetailSheet), findsOneWidget);
  });

  testWidgets('an unlisted row: Share sends a PNG named after the ID', (
    tester,
  ) async {
    await openRow(tester, _row('TX2', 'NOT_A_SERVICE'));

    expect(find.text('View Receipt'), findsNothing);
    await tester.tap(find.text('Share'));
    await settle(tester);

    expect(captured.single.txId, 'TX2');
    expect(shared.single, startsWith('TAP_Receipt_TX2_'));
    expect(receipts.requests, isEmpty);
  });

  testWidgets('isDownloadable true on an unlisted type shows View Receipt '
      'and sends the type untouched', (tester) async {
    await openRow(tester, _row('TX3', 'ODD_TYPE ', isDownloadable: true));

    expect(find.text('Share'), findsNothing);
    await tester.tap(find.text('View Receipt'));
    await settle(tester);

    expect(receipts.requests.single.transactionType, 'ODD_TYPE ');
  });

  testWidgets('isDownloadable false on a listed type shows Share', (
    tester,
  ) async {
    await openRow(tester, _row('TX4', 'DPDCPR', isDownloadable: false));

    expect(find.text('View Receipt'), findsNothing);
    expect(find.text('Share'), findsOneWidget);
  });
}

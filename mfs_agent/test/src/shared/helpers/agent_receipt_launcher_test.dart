import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:agentapp/data/api/encrypted_query_payload.dart';
import 'package:agentapp/data/api/api_result.dart';
import 'package:agentapp/src/core/receipt/bloc/receipt_download_bloc.dart';
import 'package:agentapp/src/core/receipt/data/models/receipt_details_response_data_model.dart';
import 'package:agentapp/src/core/receipt/data/receipt_repository_impl.dart';
import 'package:agentapp/src/core/receipt/data/sources/receipt_details_api_service.dart';
import 'package:agentapp/src/core/receipt/domain/receipt_repository.dart';
import 'package:agentapp/services/utility_bill_service.dart';
import 'package:agentapp/src/features/statement/domain/entities/statement_item.dart';
import 'package:agentapp/src/features/statement/domain/repositories/statement_repository.dart';
import 'package:agentapp/src/features/statement/presentation/screens/statement_screen.dart';
import 'package:agentapp/src/features/statement/presentation/widgets/mini_statement_tile.dart';
import 'package:agentapp/src/shared/helpers/agent_receipt_defaults.dart';
import 'package:agentapp/src/shared/helpers/agent_receipt_launcher.dart';
import 'package:agentapp/src/shared/helpers/agent_receipt_listener.dart';
import 'package:agentapp/receipt_kit/printer/printer.dart';
import 'package:agentapp/receipt_kit/receipt/receipt.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mocktail/mocktail.dart';

import '../../../support/fake_printer_transport.dart';
import '../../../support/memory_printer_prefs.dart';

class _ReceiptService extends Mock implements ReceiptDetailsApiService {}

/// A statement list without the network call.
class _Statement implements StatementRepository {
  _Statement(this._items);

  final List<StatementItem> _items;

  @override
  Future<ApiResult<List<StatementItem>>> getMiniStatement() async =>
      ApiSuccess(_items);
}

Map<String, String> _en() => (jsonDecode(
  File('assets/language/en.json').readAsStringSync(),
) as Map<String, dynamic>).map((k, v) => MapEntry(k, '$v'));

Map<String, dynamic> _fixture() =>
    jsonDecode(
        File('test/fixtures/receipt/dpdcpr_receipt_download.json')
            .readAsStringSync(),
      ) as Map<String, dynamic>
      // No network logo: a widget test has no HTTP or cache plugins.
      ..['logo'] = null;

/// The listener sits above the Navigator, as in main.dart. The bloc is made
/// here, inside the test's fake-async zone, so its events run under pump.
Future<void> _pumpApp(
  WidgetTester tester, {
  ReceiptDownloadBloc? bloc,
  Widget home = const Scaffold(body: SizedBox()),
}) async {
  // permanent, as in get_di.dart: a route change must not delete it.
  bloc ??= Get.put<ReceiptDownloadBloc>(
    ReceiptDownloadBloc(Get.find<ReceiptRepository>()),
    permanent: true,
  );
  await tester.pumpWidget(
    GetMaterialApp(
      translationsKeys: {'en_US': _en()},
      locale: const Locale('en', 'US'),
      builder: (context, child) =>
          AgentReceiptListener(bloc: bloc, child: child!),
      home: home,
    ),
  );
}

class _FakeRepository implements ReceiptRepository {
  _FakeRepository(this._answer);

  final Future<ApiResult<ReceiptData>> Function() _answer;

  @override
  Future<ApiResult<ReceiptData>> load(ReceiptRequest request) => _answer();
}

/// Lets the fake service answer and the dialogs animate in.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late _ReceiptService service;

  setUpAll(() => registerFallbackValue(<String, dynamic>{}));

  setUp(() {
    service = _ReceiptService();
    Get.put<ReceiptRepository>(ReceiptRepositoryImpl(service));
  });

  tearDown(() {
    // Not awaited: the bloc lives in the test's fake-async zone, where
    // close() cannot finish outside a pump.
    if (Get.isRegistered<ReceiptDownloadBloc>()) {
      unawaited(Get.find<ReceiptDownloadBloc>().close());
    }
    Get.reset();
  });

  void answer(Future<ReceiptDetailsResponseDataModel> Function() body) =>
      when(() => service.getReceiptData(any())).thenAnswer((_) => body());

  /// Exactly one request reached the service, carrying this id and type.
  void verifyOneRequest(String id, String type) {
    final extras =
        verify(() => service.getReceiptData(captureAny())).captured.single
            as Map<String, dynamic>;
    expect((extras[kEncryptedQueryExtra] as EncryptedQueryPayload).toJson(), {
      'transactionId': id,
      'transactionType': type,
    });
  }

  group('U1 showAgentReceipt', () {
    testWidgets('opens the receipt dialog with the fixture', (tester) async {
      answer(() async => ReceiptDetailsResponseDataModel.fromJson(_fixture()));
      await _pumpApp(tester);

      showAgentReceipt(
        transactionType: 'DPDCPR',
        transactionId: 'DPDCR197E79O656',
      );
      await _settle(tester);

      verifyOneRequest('DPDCR197E79O656', 'DPDCPR');
      expect(find.byType(AppReceiptDialog), findsOneWidget);
      expect(find.text('Money Receipt'), findsOneWidget);
      expect(find.text('DPDC Prepaid'), findsOneWidget);
      // The processing dialog is gone.
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('an ERROR response shows the server message, no receipt', (
      tester,
    ) async {
      answer(
        () async => ReceiptDetailsResponseDataModel.fromJson({
          'responseType': 'ERROR',
          'responseCode': '501',
          'responseMessage': 'Transaction not found',
        }),
      );
      await _pumpApp(tester);

      showAgentReceipt(transactionType: 'DPDCPR', transactionId: 'X1');
      await _settle(tester);

      expect(find.byType(AppReceiptDialog), findsNothing);
      expect(find.text('Transaction not found'), findsOneWidget);
      expect(find.text('Back'), findsOneWidget);

      // Back closes only the error dialog.
      await tester.tap(find.text('Back'));
      await _settle(tester);
      expect(find.text('Transaction not found'), findsNothing);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('a DioException shows the server message', (tester) async {
      answer(
        () async => throw dio.DioException(
          requestOptions: dio.RequestOptions(path: '/receipt_download'),
          response: dio.Response(
            requestOptions: dio.RequestOptions(path: '/receipt_download'),
            statusCode: 500,
            data: {'message': 'Server busy'},
          ),
        ),
      );
      await _pumpApp(tester);

      showAgentReceipt(transactionType: 'DPDCPR', transactionId: 'X1');
      await _settle(tester);

      expect(find.byType(AppReceiptDialog), findsNothing);
      expect(find.text('Server busy'), findsOneWidget);
    });

    testWidgets('any other exception shows something_went_wrong', (
      tester,
    ) async {
      answer(() async => throw StateError('boom'));
      await _pumpApp(tester);

      showAgentReceipt(transactionType: 'DPDCPR', transactionId: 'X1');
      await _settle(tester);

      expect(find.byType(AppReceiptDialog), findsNothing);
      expect(find.text('Something Went Wrong'), findsOneWidget);
    });

    testWidgets('empty sections show data_not_found', (tester) async {
      answer(
        () async => ReceiptDetailsResponseDataModel.fromJson({
          'responseType': 'success',
          'responseCode': '000',
          'billingData': [],
        }),
      );
      await _pumpApp(tester);

      showAgentReceipt(transactionType: 'DPDCPR', transactionId: 'X1');
      await _settle(tester);

      expect(find.byType(AppReceiptDialog), findsNothing);
      expect(find.text('Data not found'), findsOneWidget);
    });

    testWidgets('a second call while loading is ignored', (tester) async {
      final pending = Completer<ReceiptDetailsResponseDataModel>();
      answer(() => pending.future);
      await _pumpApp(tester);

      showAgentReceipt(transactionType: 'DPDCPR', transactionId: 'X1');
      showAgentReceipt(transactionType: 'DPDCPR', transactionId: 'X1');
      await tester.pump();
      pending.complete(ReceiptDetailsResponseDataModel.fromJson(_fixture()));
      await _settle(tester);

      verifyOneRequest('X1', 'DPDCPR');
      expect(find.byType(AppReceiptDialog), findsOneWidget);
    });

    testWidgets('an unlisted type is requested when the caller asks', (
      tester,
    ) async {
      answer(() async => ReceiptDetailsResponseDataModel.fromJson(_fixture()));
      await _pumpApp(tester);

      showAgentReceipt(transactionType: 'NOT_A_SERVICE', transactionId: 'X1');
      await _settle(tester);

      verifyOneRequest('X1', 'NOT_A_SERVICE');
    });
  });

  // Characterisation tests on already-wired call sites: green on first run.
  group('U1 other entry points', () {
    testWidgets('View Receipt on a statement row opens the receipt dialog', (
      tester,
    ) async {
      answer(() async => ReceiptDetailsResponseDataModel.fromJson(_fixture()));
      Get.put<StatementRepository>(
        _Statement([
          const StatementItem(
            transactionType: 'DPDCPR',
            amount: 100,
            transactionDate: '2025-01-02T10:00:00',
            txCode: 'DPDCR197E79O656',
            receiverName: 'Receiver',
            receiverNumber: '',
            actionType: 'DEBIT',
            isDownloadable: true,
          ),
        ]),
      );
      await _pumpApp(tester, home: const StatementScreen());
      await tester.pump();
      await tester.pump();

      await tester.tap(find.byType(MiniStatementTile));
      await tester.pumpAndSettle();
      await tester.tap(find.text('View Receipt'));
      await _settle(tester);

      verifyOneRequest('DPDCR197E79O656', 'DPDCPR');
      expect(find.byType(AppReceiptDialog), findsOneWidget);
      expect(find.text('Money Receipt'), findsOneWidget);
    });

    testWidgets('the utility bill success button opens the receipt dialog', (
      tester,
    ) async {
      answer(() async => ReceiptDetailsResponseDataModel.fromJson(_fixture()));
      await _pumpApp(tester);

      UtilityBillService().onDownloadReceiptButtonPressed(
        serviceCode: 'DPDCPR',
        trxRefNo: 'DPDCR197E79O656',
      );
      await _settle(tester);

      expect(find.byType(AppReceiptDialog), findsOneWidget);
      expect(find.text('Money Receipt'), findsOneWidget);
    });
  });

  testWidgets('an empty transaction id never calls the service', (
    tester,
  ) async {
    await _pumpApp(tester);
    showAgentReceipt(transactionType: 'DPDCPR', transactionId: '');
    await _settle(tester);
    verifyNever(() => service.getReceiptData(any()));
    expect(find.byType(AppReceiptDialog), findsNothing);
  });

  group('listener', () {
    const sheet = Key('sheet');

    Future<void> openSheet(WidgetTester tester) async {
      unawaited(
        Get.bottomSheet<void>(
          Container(key: sheet, height: 200, color: Colors.white),
        ),
      );
      await _settle(tester);
    }

    Future<ReceiptDownloadBloc> pumpWith(
      WidgetTester tester,
      Future<ApiResult<ReceiptData>> Function() answer,
    ) async {
      final bloc = ReceiptDownloadBloc(_FakeRepository(answer));
      Get.put<ReceiptDownloadBloc>(bloc, permanent: true);
      await _pumpApp(tester, bloc: bloc);
      return bloc;
    }

    void request() =>
        showAgentReceipt(transactionId: 'X1', transactionType: 'T');

    testWidgets('a bottom sheet under the processing dialog survives a '
        'receipt', (tester) async {
      answer(() async => ReceiptDetailsResponseDataModel.fromJson(_fixture()));
      await _pumpApp(tester);
      await openSheet(tester);

      showAgentReceipt(transactionType: 'DPDCPR', transactionId: 'X1');
      await _settle(tester);

      expect(find.byType(AppReceiptDialog), findsOneWidget);
      expect(find.byKey(sheet), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('a bottom sheet under the processing dialog survives an '
        'error', (tester) async {
      answer(() async => throw StateError('boom'));
      await _pumpApp(tester);
      await openSheet(tester);

      showAgentReceipt(transactionType: 'DPDCPR', transactionId: 'X1');
      await _settle(tester);
      await tester.tap(find.text('Back'));
      await _settle(tester);

      expect(find.text('Something Went Wrong'), findsNothing);
      expect(find.byKey(sheet), findsOneWidget);
    });

    testWidgets('a session redirect while loading is not popped', (
      tester,
    ) async {
      final pending = Completer<ApiResult<ReceiptData>>();
      await pumpWith(tester, () => pending.future);
      request();
      await tester.pump();

      unawaited(Get.offAll<void>(() => const Scaffold(body: Text('login'))));
      await _settle(tester);
      unawaited(
        Get.to<void>(
          () => const Scaffold(body: Text('pin')),
          preventDuplicates: false,
        ),
      );
      await _settle(tester);
      pending.complete(const ApiFailure(message: 'Hidden', statusCode: 409));
      await _settle(tester);

      expect(find.text('pin'), findsOneWidget);
    });

    testWidgets('a blank message shows something_went_wrong', (tester) async {
      await pumpWith(tester, () async => const ApiFailure(message: '  '));
      request();
      await _settle(tester);

      expect(find.text('Something Went Wrong'), findsOneWidget);
    });

    testWidgets('a missing message shows something_went_wrong', (tester) async {
      await pumpWith(tester, () async => throw StateError('boom'));
      request();
      await _settle(tester);

      expect(find.text('Something Went Wrong'), findsOneWidget);
    });

    testWidgets('a failure handled elsewhere shows nothing', (tester) async {
      await pumpWith(
        tester,
        () async => const ApiFailure(message: 'Hidden', statusCode: 406),
      );
      request();
      await _settle(tester);

      expect(find.text('Hidden'), findsNothing);
      expect(find.text('Back'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(Scaffold), findsOneWidget);
    });
  });

  group('U3 print', () {
    testWidgets('two quick Print taps start one job: one connect, one write', (
      tester,
    ) async {
      final transport = FakePrinterTransport();
      final prefs = MemoryPrinterPrefs();
      await prefs.rememberDevice(FakePrinterTransport.bonded.first);
      final service = PrintJobService(
        PrintJobBloc(
          transport: transport,
          prefs: prefs,
          render: (_, _) async => Uint8List.fromList([1, 2, 3, 4]),
          testPageStrings: agentPrintTestPageStrings,
        ),
      );
      Get.put<PrintJobService>(service);
      await _pumpApp(tester);
      final context = tester.element(find.byType(Scaffold));
      const data = ReceiptData(
        sections: [
          ReceiptSection(
            title: 'Payment',
            rows: [ReceiptRow(label: 'Id', value: 'X1')],
          ),
        ],
      );

      unawaited(agentPrintReceipt(context, data));
      unawaited(agentPrintReceipt(context, data));
      for (var i = 0; i < 50 && service.bloc.state is! PrintDone; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(service.bloc.state, isA<PrintDone>());
      expect(transport.callNames.where((c) => c == 'connect'), hasLength(1));
      expect(transport.writes, hasLength(1));
      expect(find.byType(AppPrinterSheet), findsOneWidget);
      // "Sent to printer" shows above the sheet, not in the page behind.
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Sent to printer').hitTestable(), findsOneWidget);

      // Let "Done" close the sheet, then release the bloc.
      await tester.pump(AppPrinterSheet.doneLinger);
      await _settle(tester);
      // Not awaited: under the fake clock close() never resolves; pumping
      // lets its teardown timers run so none is left pending.
      unawaited(service.bloc.close());
      await _settle(tester);
      await tester.pump(const Duration(seconds: 5));
    });
  });
}

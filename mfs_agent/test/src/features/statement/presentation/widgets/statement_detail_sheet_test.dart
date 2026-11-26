import 'dart:async';

import 'package:agentapp/data/api/api_result.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/receipt_kit/receipt/receipt.dart';
import 'package:agentapp/receipt_kit/ui/kit_button.dart';
import 'package:agentapp/receipt_kit/ui/kit_divider.dart';
import 'package:agentapp/src/core/receipt/bloc/receipt_download_bloc.dart';
import 'package:agentapp/src/core/receipt/domain/receipt_repository.dart';
import 'package:agentapp/src/features/statement/domain/entities/statement_item.dart';
import 'package:agentapp/src/features/statement/presentation/widgets/statement_detail_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

class _Share {
  final captured = <GenericReceipt>[];
  final shared = <({String fileName, String? text, Rect? origin})>[];
  Completer<Uint8List?>? hold;

  GenericReceiptShareBloc bloc() => GenericReceiptShareBloc(
    capture: (receipt) {
      captured.add(receipt);
      return hold?.future ?? Future.value(Uint8List.fromList([1]));
    },
    ports: ReceiptPorts(
      saveImage: (_, {required fileName}) async => ReceiptExportOutcome.failed,
      shareImage: (png, {required fileName, text, origin}) async {
        shared.add((fileName: fileName, text: text, origin: origin));
        return ReceiptExportOutcome.success;
      },
      showMessage: (_, {required kind, actionLabel, onAction}) {},
      openSettings: () async {},
      haptic: () async {},
    ),
    failedMessage: () => 'failed',
  );
}

void main() {
  late _Share share;
  late _Requests repo;
  late List<String> platformCalls;
  String? clipboard;

  setUp(() {
    share = _Share();
    repo = _Requests();
    platformCalls = [];
    clipboard = null;
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          platformCalls.add(call.method);
          if (call.method == 'Clipboard.setData') {
            clipboard = (call.arguments as Map)['text'] as String?;
          }
          return null;
        });
  });

  tearDown(() {
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
    // Not awaited: the bloc lives in the test's fake-async zone.
    if (Get.isRegistered<ReceiptDownloadBloc>()) {
      unawaited(Get.find<ReceiptDownloadBloc>().close());
    }
    Get.reset();
  });

  /// Opens the sheet over a page that provides [bloc], as the screen does.
  Future<void> openSheet(
    WidgetTester tester,
    StatementItem item, {
    GenericReceiptShareBloc? bloc,
    Size size = const Size(400, 800),
    double textScale = 1,
  }) async {
    final shareBloc = bloc ?? share.bloc();
    addTearDown(() => unawaited(shareBloc.close()));
    await pumpStatementApp(
      tester,
      BlocProvider.value(
        value: shareBloc,
        child: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showStatementDetailSheet(context, item: item),
              child: const Text('open'),
            ),
          ),
        ),
      ),
      size: size,
      textScale: textScale,
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  // Outlives the message timer (3 s) so none is left pending.
  Future<void> letMessageGo(WidgetTester tester) =>
      tester.pump(const Duration(seconds: 4));

  testWidgets('shows the type and the five facts', (tester) async {
    await openSheet(tester, statementItem());

    expect(find.text('BKASH'), findsOneWidget);
    for (final label in [
      'Name',
      'Time',
      'Amount',
      'Number',
      'Transaction ID',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('Rahim'), findsOneWidget);
    expect(find.text('- ৳ 100.00'), findsOneWidget);
    expect(find.text('01733333333'), findsOneWidget);
    expect(find.text('TX1'), findsOneWidget);
  });

  testWidgets('light lines part the header, the rows and the columns', (
    tester,
  ) async {
    await openSheet(tester, statementItem());

    // Under the header and between the three rows; none doubled.
    final lines = tester.widgetList<Divider>(find.byType(Divider));
    expect(lines, hasLength(3));
    expect(find.byType(KitVerticalDivider), findsNWidgets(2));
    for (final line in lines) {
      expect((line.thickness, line.color), (0.3, Colors.black26));
    }
    for (final line in tester.widgetList<VerticalDivider>(
      find.byType(VerticalDivider),
    )) {
      expect((line.thickness, line.color), (0.3, Colors.black26));
    }
    expect(
      tester.getSize(find.byType(KitVerticalDivider).first).height,
      greaterThan(20),
    );
  });

  group('amount', () {
    Color? colorOf(WidgetTester tester, String text) =>
        tester.widget<Text>(find.text(text)).style?.color;

    testWidgets('a credit is green with no sign', (tester) async {
      await openSheet(tester, statementItem(action: 'CREDIT'));

      expect(colorOf(tester, '৳ 100.00'), PrimaryColor);
    });

    testWidgets('a debit is red with "- "', (tester) async {
      await openSheet(tester, statementItem());

      expect(colorOf(tester, '- ৳ 100.00'), ErrorColor);
    });

    testWidgets('an unknown direction has no sign and no colour', (
      tester,
    ) async {
      await openSheet(tester, statementItem(action: 'WHAT'));

      expect(colorOf(tester, '৳ 100.00'), isNull);
    });
  });

  testWidgets('a blank type shows a dash as the title', (tester) async {
    await openSheet(tester, statementItem(type: ' '));

    expect(find.text('-'), findsOneWidget);
  });

  testWidgets('Close pops the sheet', (tester) async {
    await openSheet(tester, statementItem());

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    expect(find.byType(StatementDetailSheet), findsNothing);
  });

  group('transaction ID copy', () {
    testWidgets('a tap copies the ID, buzzes and shows the message above the '
        'sheet', (tester) async {
      await openSheet(tester, statementItem());

      await tester.tap(find.text('TX1'));
      await tester.pump();

      expect(clipboard, 'TX1');
      expect(platformCalls, contains('HapticFeedback.vibrate'));
      expect(find.text('Transaction ID copied.').hitTestable(), findsOneWidget);
      expect(find.byType(StatementDetailSheet), findsOneWidget);
      await letMessageGo(tester);
    });

    testWidgets('the cell is a button whose label carries the ID', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await openSheet(tester, statementItem());

      final node = tester.getSemantics(
        find.bySemanticsLabel(RegExp(r'Transaction ID.*TX1')),
      );

      expect(node.flagsCollection.isButton, isTrue);
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      handle.dispose();
    });

    testWidgets('the cell is at least 48 px tall', (tester) async {
      await openSheet(tester, statementItem());

      final cell = find.ancestor(
        of: find.text('TX1'),
        matching: find.byType(InkWell),
      );

      expect(tester.getSize(cell.first).height, greaterThanOrEqualTo(48));
    });

    testWidgets('a blank ID has no copy icon and no tap', (tester) async {
      await openSheet(tester, statementItem(txCode: '  '));

      expect(find.byIcon(Icons.copy_rounded), findsNothing);
      await tester.tap(find.text('Transaction ID'));
      await tester.pump();

      expect(clipboard, isNull);
      expect(find.text('Transaction ID copied.'), findsNothing);
    });
  });

  group('downloadable row', () {
    testWidgets('shows only View Receipt and requests the untouched type', (
      tester,
    ) async {
      Get.put<ReceiptDownloadBloc>(ReceiptDownloadBloc(repo), permanent: true);
      await openSheet(
        tester,
        statementItem(type: 'DPDC_PR ', txCode: ' TX1', isDownloadable: true),
      );

      expect(find.text('Share'), findsNothing);
      await tester.tap(find.text('View Receipt'));
      await tester.pump();

      expect(repo.requests, hasLength(1));
      expect(repo.requests.single.transactionId, ' TX1');
      expect(repo.requests.single.transactionType, 'DPDC_PR ');
      expect(share.captured, isEmpty);
    });
  });

  group('other row', () {
    testWidgets('shows only Share and shares the picture, not the API', (
      tester,
    ) async {
      await openSheet(tester, statementItem());

      expect(find.text('View Receipt'), findsNothing);
      await tester.tap(find.text('Share'));
      await tester.pump();
      await tester.pump();

      expect(share.captured.single.txId, 'TX1');
      final sent = share.shared.single;
      expect(sent.fileName, startsWith('TAP_Receipt_TX1_'));
      expect(sent.text, 'BKASH receipt · TrxID TX1 · ৳ 100.00 · 15/03/2024');
      expect(Get.isRegistered<ReceiptDownloadBloc>(), isFalse);
    });

    testWidgets('anchors the iPad popover on the Share button', (tester) async {
      await openSheet(tester, statementItem());

      final button = tester.getRect(find.byType(KitButton));
      await tester.tap(find.text('Share'));
      await tester.pump();
      await tester.pump();

      expect(share.shared.single.origin, button);
    });

    testWidgets('while sharing the button shows progress and is disabled', (
      tester,
    ) async {
      share.hold = Completer<Uint8List?>();
      await openSheet(tester, statementItem());

      await tester.tap(find.text('Share'));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Share'), findsNothing);
      await tester.tap(find.byType(KitButton), warnIfMissed: false);
      await tester.pump();
      expect(share.captured, hasLength(1));

      share.hold!.complete(Uint8List.fromList([1]));
      await tester.pump();
      await tester.pump();

      expect(find.text('Share'), findsOneWidget);
      expect(share.shared, hasLength(1));
    });

    testWidgets('a share survives its sheet closing, and a second sheet opened '
        'meanwhile does not act', (tester) async {
      share.hold = Completer<Uint8List?>();
      await openSheet(tester, statementItem());
      await tester.tap(find.text('Share'));
      await tester.pump();

      // The spinner never settles, so pump a fixed time.
      await tester.tap(find.byTooltip('Close'));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('open'));
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(KitButton), warnIfMissed: false);
      await tester.pump();
      expect(share.captured, hasLength(1));

      share.hold!.complete(Uint8List.fromList([1]));
      await tester.pump();
      await tester.pump();

      expect(share.shared, hasLength(1));
      expect(find.text('Share'), findsOneWidget);
    });
  });

  group('small screen', () {
    StatementItem long({required bool downloadable}) => statementItem(
      type: 'Utility bill payment',
      txCode: 'TXN1234567890123456789012345',
      isDownloadable: downloadable,
    );

    for (final downloadable in [false, true]) {
      testWidgets('2x text does not overflow (downloadable: $downloadable)', (
        tester,
      ) async {
        await openSheet(
          tester,
          long(downloadable: downloadable),
          size: const Size(320, 480),
          textScale: 2,
        );

        expect(tester.takeException(), isNull);
        expect(
          find.text(downloadable ? 'View Receipt' : 'Share').hitTestable(),
          findsOneWidget,
        );
      });
    }
  });
}

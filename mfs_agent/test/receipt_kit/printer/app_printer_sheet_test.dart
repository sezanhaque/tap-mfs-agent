import 'dart:typed_data';

import 'package:agentapp/receipt_kit/core/printer/printer.dart';
import 'package:agentapp/receipt_kit/printer/app_printer_sheet.dart';
import 'package:agentapp/receipt_kit/printer/app_printer_strings.dart';
import 'package:agentapp/receipt_kit/printer/print_job.dart';
import 'package:agentapp/receipt_kit/printer/print_job_bloc.dart';
import 'package:agentapp/receipt_kit/printer/print_job_event.dart';
import 'package:agentapp/receipt_kit/printer/print_job_service.dart';
import 'package:agentapp/receipt_kit/printer/print_job_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_printer_transport.dart';
import '../../support/memory_printer_prefs.dart';

/// Pumps [child] under a plain `MaterialApp` (Merchant's helper also wraps
/// `ScreenUtilInit`, which the module-local kit tokens do not need).
Future<void> pumpApp(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
  await tester.pump();
}

const _testPage = PrintTestPageStrings(
  title: 'T',
  appLabel: 'App',
  appName: 'TAP',
  printerLabel: 'Printer',
  profileLabel: 'Paper',
  rulerHint: 'r',
  sampleEnglish: 'en',
  sampleBangla: 'bn',
  tokenLabel: 'Token',
  end: 'END',
);

final _strings = PrinterStrings(
  selectPrinter: 'Select printer',
  close: 'Close',
  pairedDevices: 'Paired devices',
  availableDevices: 'Available devices',
  searching: 'Searching…',
  refresh: 'Refresh',
  noPrinterFound: 'No printer found',
  unknownDevice: 'Unknown device',
  pairingHint: 'Tap a printer.',
  iosClassicHint: 'BLE only',
  permissionDenied: 'Permission needed',
  permissionPermanentlyDenied: 'Allow in settings',
  allowPermission: 'Allow',
  openAppSettings: 'Open settings',
  bluetoothOff: 'Bluetooth off',
  turnOnBluetooth: 'Turn on Bluetooth',
  locationOff: 'Location off',
  unsupported: 'Unsupported',
  pairing: 'Pairing…',
  rendering: 'Preparing…',
  connecting: 'Connecting…',
  sending: 'Printing…',
  printingTo: (p) => 'Printing to $p',
  changePrinter: 'Change printer',
  done: 'Done',
  sent: 'Sent to printer',
  retry: 'Retry',
  cancel: 'Cancel',
  testPrintHint: 'Hold for test page.',
  paperSize58: '58 mm',
  paperSize80: '80 mm',
  failureMessage: (code) => 'failed:$code',
  testPage: _testPage,
);

void main() {
  late FakePrinterTransport transport;
  late PrintJobBloc bloc;
  final messages = <String>[];

  setUp(() {
    transport = FakePrinterTransport(
      speed: const Duration(milliseconds: 1),
      discoveryStep: const Duration(milliseconds: 5),
    );
    bloc = PrintJobBloc(
      transport: transport,
      prefs: MemoryPrinterPrefs(),
      render: (_, _) async => Uint8List.fromList([1]),
      testPageStrings: () => _testPage,
    );
    messages.clear();
  });

  tearDown(() => bloc.close());

  Future<void> pumpSheet(WidgetTester tester) => pumpApp(
    tester,
    BlocProvider<PrintJobBloc>.value(
      value: bloc,
      child: AppPrinterSheet(strings: _strings, showMessage: messages.add),
    ),
  );

  testWidgets(
    'permission denied shows Allow; permanently shows Open settings',
    (tester) async {
      await pumpSheet(tester);
      bloc.emit(const PrintPermissionDenied(permanently: false));
      await tester.pump();
      expect(find.text('Permission needed'), findsOneWidget);
      expect(find.text('Allow'), findsOneWidget);

      bloc.emit(const PrintPermissionDenied(permanently: true));
      await tester.pump();
      expect(find.text('Allow in settings'), findsOneWidget);
      expect(find.text('Open settings'), findsOneWidget);
    },
  );

  testWidgets('Open settings opens the app settings', (tester) async {
    await pumpSheet(tester);
    bloc.emit(const PrintPermissionDenied(permanently: true));
    await tester.pump();
    await tester.tap(find.text('Open settings'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    expect(transport.calls, contains('openAppSettings'));
  });

  testWidgets('Bluetooth off offers the enable action', (tester) async {
    await pumpSheet(tester);
    bloc.emit(const PrintBluetoothOff());
    await tester.pump();
    expect(find.text('Turn on Bluetooth'), findsOneWidget);
  });

  testWidgets(
    'the device list shows bonded first, then discovered, with paper chips',
    (tester) async {
      await pumpSheet(tester);
      bloc.emit(
        PrintSelectingDevice(
          bonded: FakePrinterTransport.bonded,
          discovered: FakePrinterTransport.nearby,
          lastDevice: FakePrinterTransport.bonded.first,
        ),
      );
      await tester.pump();
      expect(find.text('Paired devices'), findsOneWidget);
      expect(find.text('Available devices'), findsOneWidget);
      expect(find.text('MP58C7 Printer'), findsOneWidget);
      expect(find.text('POS-5890'), findsOneWidget);
      expect(find.text('58 mm'), findsNWidgets(4));

      await tester.tap(find.text('58 mm').first, warnIfMissed: true);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      expect(bloc.state, isA<PrintSelectingDevice>());
      expect((bloc.state as PrintSelectingDevice).profiles, isNotEmpty);
      expect(find.text('80 mm'), findsOneWidget);
    },
  );

  testWidgets('progress shows the step and Change printer', (tester) async {
    await pumpSheet(tester);
    bloc.emit(
      PrintSending(
        FakePrinterTransport.bonded.first,
        PrinterProfile.mm58,
        sent: 5,
        total: 10,
      ),
    );
    await tester.pump();
    expect(find.text('Printing to MP58C7 Printer'), findsOneWidget);
    expect(find.text('Printing…'), findsOneWidget);
    expect(find.text('Change printer'), findsOneWidget);
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, 0.5);
  });

  testWidgets('a retriable failure offers Retry and Change printer', (
    tester,
  ) async {
    await pumpSheet(tester);
    bloc.emit(
      PrintFailed(
        const PrinterFailure.connectFailed(),
        device: FakePrinterTransport.bonded.first,
        profile: PrinterProfile.mm58,
      ),
    );
    await tester.pump();
    expect(find.text('failed:connect-failed'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Change printer'), findsOneWidget);
  });

  testWidgets('done reports the message', (tester) async {
    await pumpSheet(tester);
    bloc.emit(
      PrintDone(FakePrinterTransport.bonded.first, PrinterProfile.mm58),
    );
    await tester.pump();
    expect(messages, ['Sent to printer']);
    await tester.pump(AppPrinterSheet.doneLinger);
  });

  testWidgets('tapping a device selects it', (tester) async {
    await pumpSheet(tester);
    // A job must be pending for a selection to mean anything.
    await tester.runAsync(() async {
      bloc.add(const PrintRequested(PrintJob(document: PrintDocument([]))));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();
    expect(bloc.state, isA<PrintSelectingDevice>());
    await tester.tap(find.text('MP58C7 Printer'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    expect(
      transport.calls,
      contains('connect:${FakePrinterTransport.bonded.first.id}'),
    );
    // The job ran to Done, whose listener schedules the sheet's auto-close.
    await tester.pump(AppPrinterSheet.doneLinger);
  });

  // Deviation from Merchant: the progress view has its own Cancel button.
  group('Cancel', () {
    final device = FakePrinterTransport.bonded.first;

    testWidgets('is shown while Connecting', (tester) async {
      await pumpSheet(tester);
      bloc.emit(PrintConnecting(device, PrinterProfile.mm58));
      await tester.pump();
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Change printer'), findsOneWidget);
    });

    testWidgets('is absent on Done', (tester) async {
      await pumpSheet(tester);
      bloc.emit(PrintDone(device, PrinterProfile.mm58));
      await tester.pump();
      expect(find.text('Cancel'), findsNothing);
      expect(find.text('Change printer'), findsNothing);
      await tester.pump(AppPrinterSheet.doneLinger);
    });

    testWidgets('while Sending closes the sheet and cancels exactly once', (
      tester,
    ) async {
      final service = PrintJobService(bloc);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showAppPrinterSheet(
                  context: context,
                  service: service,
                  strings: _strings,
                  showMessage: messages.add,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // Park the write so the job sits in Sending.
      final write = transport.hold('write');
      await tester.runAsync(() async {
        service.start(const PrintJob(document: PrintDocument([])));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();
      await tester.tap(find.text('MP58C7 Printer'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump();
      expect(bloc.state, isA<PrintSending>());
      expect(transport.callNames, contains('write'));
      expect(find.text('Cancel'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();

      expect(find.byType(AppPrinterSheet), findsNothing);
      expect(bloc.state, isA<PrintIdle>());
      expect(
        transport.callNames.where((c) => c == 'cancelWrite'),
        hasLength(1),
      );
      expect(transport.callNames.where((c) => c == 'disconnect'), hasLength(1));
      write.complete();
    });
  });
}

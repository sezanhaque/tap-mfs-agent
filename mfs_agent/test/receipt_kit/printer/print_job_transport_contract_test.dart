import 'dart:typed_data';

import 'package:agentapp/receipt_kit/core/printer/printer.dart';
import 'package:agentapp/receipt_kit/printer/print_job.dart';
import 'package:agentapp/receipt_kit/printer/print_job_bloc.dart';
import 'package:agentapp/receipt_kit/printer/print_job_event.dart';
import 'package:agentapp/receipt_kit/printer/print_job_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_printer_transport.dart';
import '../../support/memory_printer_prefs.dart';

const _strings = PrintTestPageStrings(
  title: 'T',
  appLabel: 'App',
  appName: 'TAP',
  printerLabel: 'Printer',
  profileLabel: 'Paper',
  rulerHint: 'ruler',
  sampleEnglish: 'en',
  sampleBangla: 'bn',
  tokenLabel: 'Token',
  end: 'END',
);

const _job = PrintJob(document: PrintDocument([PrintText('hello')]));

final _printer = FakePrinterTransport.bonded.first;

/// Larger than several chunks, not a multiple of the chunk size.
final _bytes = Uint8List.fromList(List.generate(2000, (i) => i % 251));

void main() {
  late FakePrinterTransport transport;
  late MemoryPrinterPrefs prefs;

  PrintJobBloc build({
    FakePrinterScenario scenario = FakePrinterScenario.success,
  }) {
    transport = FakePrinterTransport(
      scenario: scenario,
      speed: const Duration(milliseconds: 1),
      discoveryStep: const Duration(milliseconds: 5),
    );
    prefs = MemoryPrinterPrefs();
    return PrintJobBloc(
      transport: transport,
      prefs: prefs,
      render: (job, profile) async => _bytes,
      testPageStrings: () => _strings,
      connectTimeout: const Duration(milliseconds: 50),
      discoveryTimeout: const Duration(milliseconds: 50),
    );
  }

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 80));

  Future<void> reach(PrintJobBloc bloc, bool Function(PrintJobState) test) =>
      test(bloc.state)
      ? Future<void>.value()
      : bloc.stream.firstWhere(test).timeout(const Duration(seconds: 2));

  test('T1: the write is split by chunkSize; chunks are the job, in order, '
      'each <= 512', () async {
    final bloc = build();
    await prefs.rememberDevice(_printer);
    bloc.add(const PrintRequested(_job));
    await reach(bloc, (s) => s is PrintDone || s is PrintFailed);
    expect(bloc.state, isA<PrintDone>());

    final write = transport.writes.single;
    expect(write.chunkSize, PrinterProfile.mm58.chunkSize);
    expect(write.chunkDelay, greaterThan(Duration.zero));
    expect(transport.chunks.length, (_bytes.length / 512).ceil());
    for (final chunk in transport.chunks) {
      expect(chunk.length, lessThanOrEqualTo(512));
    }
    expect([for (final c in transport.chunks) ...c], orderedEquals(_bytes));
    await bloc.close();
  });

  test('T2: disconnect only after the write future completes', () async {
    final bloc = build();
    final events = <PrinterTransportEvent>[];
    final sub = transport.events.listen(events.add);
    final sending = transport.hold('write');
    await prefs.rememberDevice(_printer);
    bloc.add(const PrintRequested(_job));
    await reach(bloc, (s) => s is PrintSending);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final writeAt = transport.calls.indexWhere((c) => c.startsWith('write'));
    expect(transport.calls.sublist(writeAt), isNot(contains('disconnect')));

    sending.complete();
    await reach(bloc, (s) => s is PrintDone || s is PrintFailed);
    await sub.cancel();
    expect(bloc.state, isA<PrintDone>());
    expect(transport.callNames.where((c) => c == 'disconnect').length, 1);
    expect(transport.callNames.indexOf('disconnect'), greaterThan(writeAt));
    // The write's last progress tick (sent == total) precedes the drop.
    final lastTick = events.lastIndexWhere(
      (e) => e is PrinterWriteProgress && e.sent == e.total,
    );
    final dropped = events.indexWhere(
      (e) =>
          e is PrinterConnectionChanged &&
          e.state == PrinterConnectionState.disconnected,
    );
    expect(lastTick, greaterThanOrEqualTo(0));
    expect(dropped, greaterThan(lastTick));
    await bloc.close();
  });

  group('T3: write fails mid-job', () {
    test('remembered printer: picker with the write-failed reason', () async {
      final bloc = build(scenario: FakePrinterScenario.writeFailsMidJob);
      await prefs.rememberDevice(_printer);
      bloc.add(const PrintRequested(_job));
      await reach(bloc, (s) => s is PrintSelectingDevice);
      await settle();
      final s = bloc.state as PrintSelectingDevice;
      expect(s.failure?.code, PrinterFailure.codeWriteFailed);
      expect(s.lastDevice, _printer);
      expect(transport.writes.length, 1);
      await bloc.close();
    });

    test('picked printer and Retry: PrintFailed write-failed, one write per '
        'run', () async {
      final bloc = build(scenario: FakePrinterScenario.writeFailsMidJob);
      bloc.add(const PrintRequested(_job));
      await settle();
      bloc.add(PrintDeviceSelected(_printer));
      await reach(bloc, (s) => s is PrintFailed);
      expect((bloc.state as PrintFailed).failure.code, 'write-failed');
      expect((bloc.state as PrintFailed).device, _printer);
      expect(transport.writes.length, 1);

      bloc.add(const PrintRetryRequested());
      await reach(bloc, (s) => s is PrintSending);
      await reach(bloc, (s) => s is PrintFailed);
      await settle();
      expect((bloc.state as PrintFailed).failure.code, 'write-failed');
      expect(transport.writes.length, 2);
      await bloc.close();
    });
  });

  test('T4: a second PrintRequested while one runs is ignored', () async {
    final bloc = build();
    await prefs.rememberDevice(_printer);
    bloc
      ..add(const PrintRequested(_job))
      ..add(const PrintRequested(_job));
    await reach(bloc, (s) => s is PrintDone || s is PrintFailed);
    await settle();
    expect(bloc.state, isA<PrintDone>());
    expect(transport.callNames.where((c) => c == 'connect').length, 1);
    expect(transport.callNames.where((c) => c == 'write').length, 1);
    await bloc.close();
  });
}

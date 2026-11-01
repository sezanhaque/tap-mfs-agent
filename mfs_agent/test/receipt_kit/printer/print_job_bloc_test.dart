import 'dart:async';
import 'dart:typed_data';

import 'package:agentapp/receipt_kit/core/printer/print_document.dart';
import 'package:agentapp/receipt_kit/core/printer/printer_failure.dart';
import 'package:agentapp/receipt_kit/core/printer/printer_profile.dart';
import 'package:agentapp/receipt_kit/core/printer/printer_transport.dart';
import 'package:agentapp/receipt_kit/printer/print_job.dart';
import 'package:agentapp/receipt_kit/printer/print_job_bloc.dart';
import 'package:agentapp/receipt_kit/printer/print_job_event.dart';
import 'package:agentapp/receipt_kit/printer/print_job_state.dart';
import 'package:bloc_test/bloc_test.dart';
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
final _nearby = FakePrinterTransport.nearby.first;

void main() {
  late FakePrinterTransport transport;
  late MemoryPrinterPrefs prefs;
  var renders = 0;

  PrintJobBloc build({
    FakePrinterScenario scenario = FakePrinterScenario.success,
    PrintRenderer? render,
    Duration teardownStepTimeout = const Duration(seconds: 5),
  }) {
    transport = FakePrinterTransport(
      scenario: scenario,
      speed: const Duration(milliseconds: 1),
      discoveryStep: const Duration(milliseconds: 5),
    );
    prefs = MemoryPrinterPrefs();
    renders = 0;
    return PrintJobBloc(
      transport: transport,
      prefs: prefs,
      render:
          render ??
          (job, profile) async {
            renders++;
            return Uint8List.fromList([1, 2, 3, 4]);
          },
      testPageStrings: () => _strings,
      connectTimeout: const Duration(milliseconds: 50),
      discoveryTimeout: const Duration(milliseconds: 50),
      teardownStepTimeout: teardownStepTimeout,
    );
  }

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 80));

  group('entry', () {
    blocTest<PrintJobBloc, PrintJobState>(
      'P1: permission asked, then the picker opens and discovery runs',
      build: build,
      act: (bloc) => bloc.add(const PrintRequested(_job)),
      wait: const Duration(milliseconds: 80),
      verify: (bloc) {
        expect(bloc.state, isA<PrintSelectingDevice>());
        final s = bloc.state as PrintSelectingDevice;
        expect(
          s.bonded.map((d) => d.id),
          FakePrinterTransport.bonded.map((d) => d.id),
        );
        expect(s.discovered.length, 2);
        expect(s.discovering, isFalse);
        expect(transport.calls, contains('requestPermissions'));
      },
    );

    blocTest<PrintJobBloc, PrintJobState>(
      'P1: a first refusal stops at permissionDenied; asking again proceeds',
      build: () =>
          build(scenario: FakePrinterScenario.permissionDeniedThenGranted),
      act: (bloc) async {
        bloc.add(const PrintRequested(_job));
        await settle();
        expect(bloc.state, const PrintPermissionDenied(permanently: false));
        bloc.add(const PrintPermissionRequested());
      },
      wait: const Duration(milliseconds: 80),
      verify: (bloc) => expect(bloc.state, isA<PrintSelectingDevice>()),
    );

    blocTest<PrintJobBloc, PrintJobState>(
      'P1: Open settings after a permanent refusal opens the app settings',
      build: build,
      act: (bloc) => bloc.add(const PrintOpenSettingsRequested()),
      verify: (_) => expect(transport.calls, contains('openAppSettings')),
    );

    blocTest<PrintJobBloc, PrintJobState>(
      'P2: Bluetooth off, then the enable prompt leads to the picker',
      build: () => build(scenario: FakePrinterScenario.bluetoothOff),
      act: (bloc) async {
        bloc.add(const PrintRequested(_job));
        await settle();
        expect(bloc.state, const PrintBluetoothOff());
        transport.scenario = FakePrinterScenario.success;
        bloc.add(const PrintEnableBluetoothRequested());
      },
      wait: const Duration(milliseconds: 80),
      verify: (bloc) => expect(bloc.state, isA<PrintSelectingDevice>()),
    );
  });

  group('job', () {
    blocTest<PrintJobBloc, PrintJobState>(
      'P7: select a bonded printer → render → connect → send → done, disconnected',
      build: build,
      act: (bloc) async {
        bloc.add(const PrintRequested(_job));
        await settle();
        bloc.add(PrintDeviceSelected(_printer));
      },
      wait: const Duration(milliseconds: 120),
      verify: (bloc) {
        expect(bloc.state, isA<PrintDone>());
        expect(renders, 1);
        expect(transport.lastWrite, [1, 2, 3, 4]);
        expect(transport.calls.where((c) => c.startsWith('pair')), isEmpty);
        expect(transport.calls.last, 'disconnect');
        expect(prefs.lastDevice, _printer);
      },
    );

    blocTest<PrintJobBloc, PrintJobState>(
      'an unbonded device is paired first; P4 pairing failure is reported',
      build: () => build(scenario: FakePrinterScenario.pairFails),
      act: (bloc) async {
        bloc.add(const PrintRequested(_job));
        await settle();
        bloc.add(PrintDeviceSelected(_nearby));
      },
      wait: const Duration(milliseconds: 80),
      verify: (bloc) {
        expect(transport.calls, contains('pair:${_nearby.id}'));
        expect(
          bloc.state,
          PrintFailed(
            const PrinterFailure.pairFailed(),
            device: _nearby,
            profile: PrinterProfile.mm58,
          ),
        );
      },
    );

    blocTest<PrintJobBloc, PrintJobState>(
      'P5: a remembered printer that times out falls back to the picker',
      build: () => build(scenario: FakePrinterScenario.connectTimeout),
      seed: () => const PrintIdle(),
      act: (bloc) async {
        await prefs.rememberDevice(_printer);
        bloc.add(const PrintRequested(_job));
      },
      wait: const Duration(milliseconds: 120),
      verify: (bloc) {
        final s = bloc.state;
        expect(s, isA<PrintSelectingDevice>());
        expect(
          (s as PrintSelectingDevice).failure,
          const PrinterFailure.connectTimeout(),
        );
        expect(s.lastDevice, _printer);
      },
    );

    blocTest<PrintJobBloc, PrintJobState>(
      'P6: a disconnect mid-write fails with retry available',
      build: () => build(scenario: FakePrinterScenario.disconnectMidJob),
      act: (bloc) async {
        bloc.add(const PrintRequested(_job));
        await settle();
        bloc.add(PrintDeviceSelected(_printer));
      },
      wait: const Duration(milliseconds: 120),
      verify: (bloc) {
        expect(bloc.state, isA<PrintFailed>());
        final failed = bloc.state as PrintFailed;
        expect(failed.failure, const PrinterFailure.disconnected());
        expect(failed.canRetry, isTrue);
      },
    );

    blocTest<PrintJobBloc, PrintJobState>(
      'retry re-runs the same job on the same device',
      build: () => build(scenario: FakePrinterScenario.disconnectMidJob),
      act: (bloc) async {
        bloc.add(const PrintRequested(_job));
        await settle();
        bloc.add(PrintDeviceSelected(_printer));
        await Future<void>.delayed(const Duration(milliseconds: 100));
        transport.scenario = FakePrinterScenario.success;
        bloc.add(const PrintRetryRequested());
      },
      wait: const Duration(milliseconds: 120),
      verify: (bloc) {
        expect(bloc.state, isA<PrintDone>());
        expect(renders, 2);
      },
    );

    blocTest<PrintJobBloc, PrintJobState>(
      'a second Print while one runs is dropped',
      build: build,
      act: (bloc) async {
        bloc.add(const PrintRequested(_job));
        bloc.add(const PrintRequested(_job));
      },
      wait: const Duration(milliseconds: 80),
      verify: (bloc) =>
          expect(transport.calls.where((c) => c == 'availability').length, 1),
    );

    blocTest<PrintJobBloc, PrintJobState>(
      'long-press prints the test page with the device profile',
      build: build,
      act: (bloc) async {
        bloc.add(const PrintRequested(_job));
        await settle();
        bloc.add(PrintProfileChanged(_printer, PrinterProfile.mm80.id));
        bloc.add(PrintTestPageRequested(_printer));
      },
      wait: const Duration(milliseconds: 120),
      verify: (bloc) {
        expect(bloc.state, isA<PrintDone>());
        expect((bloc.state as PrintDone).profile, PrinterProfile.mm80);
        expect(prefs.profileIdFor(_printer.id), 'mm80');
      },
    );

    blocTest<PrintJobBloc, PrintJobState>(
      'cancel stops discovery and goes idle',
      build: build,
      act: (bloc) async {
        bloc.add(const PrintRequested(_job));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        bloc.add(const PrintCancelled());
      },
      wait: const Duration(milliseconds: 40),
      verify: (bloc) {
        expect(bloc.state, const PrintIdle());
        expect(transport.calls, contains('stopDiscovery'));
        expect(transport.calls, contains('disconnect'));
      },
    );

    blocTest<PrintJobBloc, PrintJobState>(
      'change printer from progress returns to the picker',
      build: build,
      act: (bloc) async {
        bloc.add(const PrintRequested(_job));
        await settle();
        bloc.add(const PrintChangePrinterRequested());
      },
      wait: const Duration(milliseconds: 80),
      verify: (bloc) => expect(bloc.state, isA<PrintSelectingDevice>()),
    );
  });

  // ---------------------------------------------------------------- Agent
  // Additions over Merchant: state-machine coverage S1-S6 not pinned above,
  // and the cancel fix (T5a-T5d).

  /// Waits until the bloc is in a state matching [test].
  Future<void> reach(PrintJobBloc bloc, bool Function(PrintJobState) test) =>
      test(bloc.state)
      ? Future<void>.value()
      : bloc.stream.firstWhere(test).timeout(const Duration(seconds: 2));

  /// Times the bloc entered the picker from another state.
  int pickerEntries(List<PrintJobState> states) {
    var entries = 0;
    for (var i = 0; i < states.length; i++) {
      if (states[i] is PrintSelectingDevice &&
          (i == 0 || states[i - 1] is! PrintSelectingDevice)) {
        entries++;
      }
    }
    return entries;
  }

  group('state machine (Agent)', () {
    blocTest<PrintJobBloc, PrintJobState>(
      'S1: a permanent refusal shows permanently denied; Open settings opens '
      'the app settings',
      build: () =>
          build(scenario: FakePrinterScenario.permissionPermanentlyDenied),
      act: (bloc) async {
        bloc.add(const PrintRequested(_job));
        await settle();
        expect(bloc.state, const PrintPermissionDenied(permanently: true));
        bloc.add(const PrintOpenSettingsRequested());
      },
      wait: const Duration(milliseconds: 40),
      verify: (_) => expect(transport.calls, contains('openAppSettings')),
    );

    blocTest<PrintJobBloc, PrintJobState>(
      'S2: Bluetooth off and the enable prompt declined opens Bluetooth '
      'settings',
      build: () => build(scenario: FakePrinterScenario.bluetoothOff),
      act: (bloc) async {
        transport.enableAccepted = false;
        bloc.add(const PrintRequested(_job));
        await settle();
        expect(bloc.state, const PrintBluetoothOff());
        bloc.add(const PrintEnableBluetoothRequested());
      },
      wait: const Duration(milliseconds: 40),
      verify: (bloc) {
        expect(transport.calls, contains('openBluetoothSettings'));
        expect(bloc.state, const PrintBluetoothOff());
      },
    );

    blocTest<PrintJobBloc, PrintJobState>(
      'S3: discovery results are de-duplicated against bonded and discovered',
      build: build,
      act: (bloc) async {
        bloc.add(const PrintRequested(_job));
        await settle();
        transport
          ..report(PrinterDeviceFound(FakePrinterTransport.bonded.first))
          ..report(PrinterDeviceFound(FakePrinterTransport.nearby.first));
      },
      wait: const Duration(milliseconds: 40),
      verify: (bloc) {
        final s = bloc.state as PrintSelectingDevice;
        expect(s.bonded.length, 2);
        expect(
          s.discovered.map((d) => d.id),
          unorderedEquals(FakePrinterTransport.nearby.map((d) => d.id)),
        );
        expect(s.discovering, isFalse);
      },
    );

    test('S5 + S6: a remembered printer prints directly, with progress, to '
        'Done', () async {
      final bloc = build();
      await prefs.rememberDevice(_printer);
      final states = <PrintJobState>[];
      final sub = bloc.stream.listen(states.add);
      bloc.add(const PrintRequested(_job));
      await reach(bloc, (s) => s is PrintDone || s is PrintFailed);
      await sub.cancel();

      final kinds = <Type>[];
      for (final s in states) {
        if (kinds.isEmpty || kinds.last != s.runtimeType) {
          kinds.add(s.runtimeType);
        }
      }
      expect(kinds, [
        PrintCheckingPermission,
        PrintRendering,
        PrintConnecting,
        PrintSending,
        PrintDone,
      ]);
      final sending = states.whereType<PrintSending>().toList();
      expect(sending.first.sent, 0);
      expect(sending.length, greaterThan(2));
      for (var i = 1; i < sending.length; i++) {
        expect(sending[i].sent, greaterThan(sending[i - 1].sent));
      }
      expect(transport.calls, contains('connect:${_printer.id}'));
      await bloc.close();
    });

    test('S5: the test page does not replace the job', () async {
      final rendered = <PrintJob>[];
      final bloc = build(
        render: (job, profile) async {
          rendered.add(job);
          return Uint8List.fromList([1, 2, 3, 4]);
        },
      );
      bloc.add(const PrintRequested(_job));
      await settle();
      bloc.add(PrintTestPageRequested(_printer));
      await reach(bloc, (s) => s is PrintDone);
      bloc.add(PrintDeviceSelected(_printer));
      await settle();
      await reach(bloc, (s) => s is PrintDone);
      expect(rendered.map((j) => j.label), ['test-page', null]);
      expect(rendered.last, same(_job));
      await bloc.close();
    });
  });

  group('cancel (Agent fix)', () {
    test('T5a: cancel while Rendering never connects or writes', () async {
      final rendering = Completer<Uint8List>();
      final bloc = build(render: (_, _) => rendering.future);
      await prefs.rememberDevice(_printer);
      bloc.add(const PrintRequested(_job));
      await reach(bloc, (s) => s is PrintRendering);
      bloc.add(const PrintCancelled());
      await reach(bloc, (s) => s is PrintIdle);

      rendering.complete(Uint8List.fromList([1, 2, 3, 4]));
      await settle();
      expect(bloc.state, const PrintIdle());
      expect(transport.callNames, isNot(contains('connect')));
      expect(transport.callNames, isNot(contains('write')));
      await bloc.close();
    });

    test('T5b: cancel while Connecting never writes and stays idle', () async {
      final bloc = build();
      final connecting = transport.hold('connect');
      await prefs.rememberDevice(_printer);
      final states = <PrintJobState>[];
      final sub = bloc.stream.listen(states.add);
      bloc.add(const PrintRequested(_job));
      await reach(bloc, (s) => s is PrintConnecting);
      bloc.add(const PrintCancelled());
      await reach(bloc, (s) => s is PrintIdle);
      final afterCancel = states.length;

      connecting.complete();
      await settle();
      await sub.cancel();
      expect(bloc.state, const PrintIdle());
      expect(states.sublist(afterCancel), isEmpty);
      expect(transport.callNames, isNot(contains('write')));
      await bloc.close();
    });

    test('T5c: cancel while Sending cancels the write, disconnects and does '
        'not reopen the picker', () async {
      final bloc = build();
      final sending = transport.hold('write');
      await prefs.rememberDevice(_printer);
      final states = <PrintJobState>[];
      final sub = bloc.stream.listen(states.add);
      bloc.add(const PrintRequested(_job));
      await reach(bloc, (s) => s is PrintSending);
      bloc.add(const PrintCancelled());
      await reach(bloc, (s) => s is PrintIdle);
      final afterCancel = states.length;
      final callsAtCancel = transport.calls.length;

      sending.complete(); // the write now fails with `cancelled`
      await settle();
      await sub.cancel();
      expect(transport.callNames, containsAll(['cancelWrite', 'disconnect']));
      expect(bloc.state, const PrintIdle());
      expect(
        states.sublist(afterCancel),
        isNot(contains(isA<PrintSelectingDevice>())),
      );
      expect(
        transport.calls.sublist(callsAtCancel),
        isNot(contains('startDiscovery')),
      );
      await bloc.close();
    });

    test('T5d: change printer while Sending shows the picker once, no '
        'failure', () async {
      final bloc = build();
      final sending = transport.hold('write');
      await prefs.rememberDevice(_printer);
      final states = <PrintJobState>[];
      final sub = bloc.stream.listen(states.add);
      bloc.add(const PrintRequested(_job));
      await reach(bloc, (s) => s is PrintSending);
      bloc.add(const PrintChangePrinterRequested());
      await reach(bloc, (s) => s is PrintSelectingDevice);

      sending.complete(); // the write now fails with `cancelled`
      await settle();
      await sub.cancel();
      expect(pickerEntries(states), 1);
      expect(states, isNot(contains(isA<PrintFailed>())));
      expect(
        states.whereType<PrintSelectingDevice>().map((s) => s.failure),
        everyElement(isNull),
      );
      expect(transport.calls.where((c) => c == 'startDiscovery').length, 1);
      expect(bloc.state, isA<PrintSelectingDevice>());
      await bloc.close();
    });
  });

  group('cancel at every step (Agent fix, round 1)', () {
    /// Starts a flow with call [name] held, cancels while it is held, then
    /// releases it. Returns states and calls seen after the cancel.
    Future<(List<PrintJobState>, List<String>)> cancelWhileHeld(
      PrintJobBloc bloc,
      String name, {
      required bool Function(PrintJobState) heldIn,
    }) async {
      final held = transport.hold(name);
      final states = <PrintJobState>[];
      final sub = bloc.stream.listen(states.add);
      bloc.add(const PrintRequested(_job));
      await reach(bloc, heldIn);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      bloc.add(const PrintCancelled());
      await reach(bloc, (s) => s is PrintIdle);
      final afterCancel = states.length;
      final callsAtCancel = transport.calls.length;
      held.complete();
      await settle();
      await sub.cancel();
      return (
        states.sublist(afterCancel),
        transport.calls.sublist(callsAtCancel),
      );
    }

    test('C1: cancel while checking availability reopens nothing', () async {
      final bloc = build();
      final (states, calls) = await cancelWhileHeld(
        bloc,
        'availability',
        heldIn: (s) => s is PrintCheckingPermission,
      );
      expect(bloc.state, const PrintIdle());
      expect(states, isEmpty);
      expect(calls, isNot(contains('startDiscovery')));
      expect(calls, isNot(contains('requestPermissions')));
      await bloc.close();
    });

    test('C2: cancel while discovery lists bonded devices', () async {
      final bloc = build();
      final (states, calls) = await cancelWhileHeld(
        bloc,
        'bondedDevices',
        heldIn: (s) => s is PrintSelectingDevice,
      );
      expect(bloc.state, const PrintIdle());
      expect(states, isEmpty);
      expect(calls, isNot(contains('startDiscovery')));
      expect(transport.calls, isNot(contains('startDiscovery')));
      await bloc.close();
    });

    test('C3: cancel while discovery stops the previous scan', () async {
      final bloc = build();
      final (states, calls) = await cancelWhileHeld(
        bloc,
        'stopDiscovery',
        heldIn: (s) => s is PrintSelectingDevice,
      );
      expect(bloc.state, const PrintIdle());
      expect(states, isEmpty);
      expect(calls, isNot(contains('bondedDevices')));
      expect(transport.calls, isNot(contains('startDiscovery')));
      await bloc.close();
    });

    test('I2a: Print again after a cancel while Connecting prints', () async {
      final bloc = build();
      final connecting = transport.hold('connect');
      await prefs.rememberDevice(_printer);
      bloc.add(const PrintRequested(_job));
      await reach(bloc, (s) => s is PrintConnecting);
      bloc.add(const PrintCancelled());
      await reach(bloc, (s) => s is PrintIdle);

      bloc.add(const PrintRequested(_job)); // the printer was off; tap again
      await reach(bloc, (s) => s is PrintDone || s is PrintFailed);
      expect(bloc.state, isA<PrintDone>());
      expect(transport.calls.where((c) => c == 'availability').length, 2);
      expect(transport.writes.length, 1);

      connecting.complete(); // the abandoned connect resolves late
      await settle();
      expect(bloc.state, isA<PrintDone>());
      expect(transport.writes.length, 1);
      await bloc.close();
    });

    test(
      'I2b: pick again after change printer while Connecting prints',
      () async {
        final bloc = build();
        bloc.add(const PrintRequested(_job));
        await settle();
        final connecting = transport.hold('connect');
        bloc.add(PrintDeviceSelected(_printer));
        await reach(bloc, (s) => s is PrintConnecting);
        bloc.add(const PrintChangePrinterRequested());
        await reach(bloc, (s) => s is PrintSelectingDevice);
        await settle();

        bloc.add(PrintDeviceSelected(_printer));
        await reach(bloc, (s) => s is PrintDone || s is PrintFailed);
        expect(bloc.state, isA<PrintDone>());
        expect(transport.writes.length, 1);

        connecting.complete();
        await settle();
        expect(bloc.state, isA<PrintDone>());
        expect(transport.writes.length, 1);
        await bloc.close();
      },
    );

    test(
      'M1: Bluetooth turned off mid-write stays BluetoothOff, no picker',
      () async {
        final bloc = build();
        final sending = transport.hold('write');
        await prefs.rememberDevice(_printer);
        final states = <PrintJobState>[];
        final sub = bloc.stream.listen(states.add);
        bloc.add(const PrintRequested(_job));
        await reach(bloc, (s) => s is PrintSending);
        transport.report(const PrinterAdapterChanged(enabled: false));
        await reach(bloc, (s) => s is PrintBluetoothOff);
        final afterOff = states.length;
        final callsAtOff = transport.calls.length;

        sending.complete(); // the write now fails with `cancelled`
        await settle();
        await sub.cancel();
        expect(bloc.state, const PrintBluetoothOff());
        expect(states.sublist(afterOff), isEmpty);
        expect(
          transport.calls.sublist(callsAtOff),
          isNot(contains('startDiscovery')),
        );
        await bloc.close();
      },
    );

    test('M2: change printer during a test page; the next pick prints the '
        'job', () async {
      final rendered = <PrintJob>[];
      final bloc = build(
        render: (job, profile) async {
          rendered.add(job);
          return Uint8List.fromList([1, 2, 3, 4]);
        },
      );
      bloc.add(const PrintRequested(_job));
      await settle();
      final connecting = transport.hold('connect');
      bloc.add(PrintTestPageRequested(_printer));
      await reach(bloc, (s) => s is PrintConnecting);
      bloc.add(const PrintChangePrinterRequested());
      await reach(bloc, (s) => s is PrintSelectingDevice);
      await settle();

      bloc.add(PrintDeviceSelected(_printer));
      await reach(bloc, (s) => s is PrintDone || s is PrintFailed);
      expect(bloc.state, isA<PrintDone>());
      expect(rendered.map((j) => j.label), ['test-page', null]);
      expect(rendered.last, same(_job));
      connecting.complete();
      await settle();
      await bloc.close();
    });
  });

  group('cancel teardown vs a newer flow (Agent fix, round 2)', () {
    /// States from the first one the new flow emits (CheckingPermission).
    List<PrintJobState> fromNewFlow(List<PrintJobState> states, int from) {
      final rest = states.sublist(from);
      final start = rest.indexWhere((s) => s is PrintCheckingPermission);
      expect(start, greaterThanOrEqualTo(0), reason: 'new flow never ran');
      return rest.sublist(start);
    }

    test('N1a: Print during a cancel teardown prints and is not reset to '
        'Idle', () async {
      final bloc = build();
      final states = <PrintJobState>[];
      final sub = bloc.stream.listen(states.add);
      bloc.add(const PrintRequested(_job));
      await settle();
      final disconnecting = transport.hold('disconnect');
      bloc.add(const PrintCancelled());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await prefs.rememberDevice(_printer);
      final from = states.length;
      final writesBefore = transport.writes.length;
      bloc.add(const PrintRequested(_job)); // tapped while teardown hangs
      await Future<void>.delayed(const Duration(milliseconds: 20));

      disconnecting.complete();
      await reach(bloc, (s) => s is PrintDone || s is PrintFailed);
      await settle();
      await sub.cancel();
      expect(bloc.state, isA<PrintDone>());
      expect(transport.writes.length - writesBefore, 1);
      expect(fromNewFlow(states, from), isNot(contains(const PrintIdle())));
      await bloc.close();
    });

    test('N1b: Print during a change-printer teardown is not replaced by the '
        'picker', () async {
      final bloc = build();
      await prefs.rememberDevice(_printer);
      final states = <PrintJobState>[];
      final sub = bloc.stream.listen(states.add);
      final sending = transport.hold('write');
      bloc.add(const PrintRequested(_job));
      await reach(bloc, (s) => s is PrintSending);
      final disconnecting = transport.hold('disconnect');
      bloc.add(const PrintChangePrinterRequested());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      final from = states.length;
      final writesBefore = transport.writes.length;
      bloc.add(const PrintRequested(_job));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      disconnecting.complete();
      await reach(bloc, (s) => s is PrintDone || s is PrintFailed);
      await settle();
      expect(bloc.state, isA<PrintDone>());
      expect(transport.writes.length - writesBefore, 1);
      expect(
        fromNewFlow(states, from),
        isNot(contains(isA<PrintSelectingDevice>())),
      );

      sending.complete(); // the abandoned first write ends late
      await settle();
      await sub.cancel();
      expect(bloc.state, isA<PrintDone>());
      await bloc.close();
    });
  });

  group('pending teardowns and run binding (Agent fix, round 3)', () {
    test('P1: a Print waiting behind a teardown is dropped by a later '
        'cancel', () async {
      final bloc = build();
      await prefs.rememberDevice(_printer);
      final states = <PrintJobState>[];
      final sub = bloc.stream.listen(states.add);
      final sending = transport.hold('write');
      bloc.add(const PrintRequested(_job));
      await reach(bloc, (s) => s is PrintSending);
      final disconnecting = transport.hold('disconnect');
      bloc.add(const PrintChangePrinterRequested());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      bloc.add(const PrintRequested(_job)); // waits behind the teardown
      await Future<void>.delayed(const Duration(milliseconds: 10));
      bloc.add(const PrintCancelled());
      await reach(bloc, (s) => s is PrintIdle);
      final from = states.length;
      final callsAt = transport.calls.length;

      disconnecting.complete();
      await settle();
      sending.complete();
      await settle();
      await sub.cancel();
      expect(bloc.state, const PrintIdle());
      expect(states.sublist(from), isEmpty);
      final after = transport.callNames.sublist(callsAt);
      expect(after, isNot(contains('availability')));
      expect(after, isNot(contains('connect')));
      expect(after, isNot(contains('write')));
      await bloc.close();
    });

    test('P3: a Print after cancel waits for a still-running change-printer '
        'teardown, then prints', () async {
      final bloc = build();
      await prefs.rememberDevice(_printer);
      final sending = transport.hold('write');
      bloc.add(const PrintRequested(_job));
      await reach(bloc, (s) => s is PrintSending);
      final disconnecting = transport.hold('disconnect');
      bloc.add(const PrintChangePrinterRequested());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      bloc.add(const PrintCancelled());
      await reach(bloc, (s) => s is PrintIdle);
      final writesBefore = transport.writes.length;

      bloc.add(const PrintRequested(_job));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      // The old disconnect is still out: connecting now would be cut by it.
      expect(bloc.state, const PrintIdle());
      expect(transport.writes.length, writesBefore);

      disconnecting.complete();
      await reach(bloc, (s) => s is PrintDone || s is PrintFailed);
      await settle();
      expect(bloc.state, isA<PrintDone>());
      expect(transport.writes.length - writesBefore, 1);
      sending.complete();
      await settle();
      expect(bloc.state, isA<PrintDone>());
      await bloc.close();
    });

    test('P2: a hung teardown step times out; the next Print runs', () async {
      final bloc = build(teardownStepTimeout: const Duration(milliseconds: 50));
      await prefs.rememberDevice(_printer);
      transport.hold('disconnect'); // never released
      bloc.add(const PrintCancelled());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      bloc.add(const PrintRequested(_job));
      await reach(bloc, (s) => s is PrintDone || s is PrintFailed);
      expect(bloc.state, isA<PrintDone>());
      expect(transport.writes.length, 1);
      await bloc.close();
    });

    test('a test page request after a cancel prints nothing', () async {
      final bloc = build();
      bloc.add(const PrintRequested(_job));
      await settle();
      bloc.add(const PrintCancelled());
      await reach(bloc, (s) => s is PrintIdle);
      bloc.add(PrintTestPageRequested(_printer));
      await settle();
      expect(bloc.state, const PrintIdle());
      expect(transport.writes, isEmpty);
      await bloc.close();
    });
  });
}

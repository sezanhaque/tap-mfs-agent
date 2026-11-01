import 'dart:async';
import 'dart:typed_data';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/kit_logger.dart';
import '../core/printer/escpos_encoder.dart';
import '../core/printer/printer_device.dart';
import '../core/printer/printer_failure.dart';
import '../core/printer/printer_prefs.dart';
import '../core/printer/printer_profile.dart';
import '../core/printer/printer_transport.dart';
import 'print_job.dart';
import 'print_job_event.dart';
import 'print_job_state.dart';

/// Turns a `PrintDocument` into ESC/POS bytes for [profile].
typedef PrintRenderer =
    Future<Uint8List> Function(PrintJob job, PrinterProfile profile);

/// The print flow (§6.2, §6.3): permission → radio → device → pair → render
/// → connect → send → done, with every failure a state the sheet can act
/// on. Owned by `PrintJobService`, never by a widget, so closing the sheet
/// mid-job neither crashes nor leaks a connection.
///
/// With a remembered printer (C3) the job goes straight to it; a connect
/// failure there falls back to the picker with that printer highlighted and
/// the reason shown.
class PrintJobBloc extends Bloc<PrintJobEvent, PrintJobState> {
  PrintJobBloc({
    required PrinterTransport transport,
    required PrinterPrefs prefs,
    required PrintRenderer render,
    required PrintTestPageStrings Function() testPageStrings,
    KitLogger? logger,
    this.connectTimeout = const Duration(seconds: 15),
    this.discoveryTimeout = const Duration(seconds: 12),
    this.teardownStepTimeout = const Duration(seconds: 5),
  }) : _transport = transport,
       _prefs = prefs,
       _render = render,
       _testPageStrings = testPageStrings,
       _logger = logger,
       super(const PrintIdle()) {
    on<PrintRequested>(_flow(_onRequested), transformer: droppable());
    on<PrintAvailabilityRechecked>(_flow(_onRecheck), transformer: droppable());
    on<PrintPermissionRequested>(
      _flow(_onPermission),
      transformer: droppable(),
    );
    on<PrintOpenSettingsRequested>(
      _flow(_onOpenSettings),
      transformer: droppable(),
    );
    on<PrintEnableBluetoothRequested>(
      _flow(_onEnable),
      transformer: droppable(),
    );
    on<PrintDiscoveryRequested>(
      _flow(_onDiscovery),
      transformer: restartable(),
    );
    on<PrintDeviceSelected>(_flow(_onDeviceSelected), transformer: droppable());
    on<PrintTestPageRequested>(_flow(_onTestPage), transformer: droppable());
    on<PrintProfileChanged>(_onProfileChanged, transformer: sequential());
    on<PrintChangePrinterRequested>(
      _flow(_onChangePrinter),
      transformer: droppable(),
    );
    on<PrintRetryRequested>(_flow(_onRetry), transformer: droppable());
    on<PrintCancelled>(_onCancelled, transformer: sequential());
    on<PrintTransportReported>(_onTransport, transformer: sequential());

    _events = _transport.events.listen(
      (event) => add(PrintTransportReported(event)),
    );
  }

  final PrinterTransport _transport;
  final PrinterPrefs _prefs;
  final PrintRenderer _render;
  final PrintTestPageStrings Function() _testPageStrings;
  final KitLogger? _logger;
  final Duration connectTimeout;
  final Duration discoveryTimeout;

  /// Bound on each teardown step, so a hung transport delays later flows
  /// (which wait for pending teardowns) by a bounded time, never forever.
  final Duration teardownStepTimeout;

  late final StreamSubscription<PrinterTransportEvent> _events;

  /// The job behind the current flow, kept across picker and retries.
  PrintJob? _job;

  /// A test page replaces [_job] for one run.
  PrintJob? _oneOffJob;

  /// Set while a write runs so a disconnect event is reported as a failure.
  bool _writing = false;

  /// The current run (Agent fix: Merchant has none). Every flow handler
  /// captures it on entry; cancel, change printer and Bluetooth off end it,
  /// so a handler started before stops at once and silently — no emit, no
  /// picker, no transport call — and frees its `droppable()` slot.
  _Run _run = _Run();

  /// Every teardown still running, and every cancel / change printer /
  /// Bluetooth-off body around one. New flow handlers start only when this
  /// is empty, so no late disconnect or final emit (Idle, picker,
  /// BluetoothOff) ever lands on a flow started later.
  final Set<Future<void>> _pending = {};

  /// Ends the current run and starts a new one, which is returned.
  _Run _invalidate() {
    _run.end();
    _run = _Run();
    _writing = false;
    _oneOffJob = null;
    return _run;
  }

  /// Adds [future] to [_pending] until it completes; returns it unchanged.
  Future<void> _track(Future<void> future) {
    late final Future<void> done;
    done = future
        .then<void>((_) {}, onError: (Object _) {})
        .whenComplete(() => _pending.remove(done));
    _pending.add(done);
    return future;
  }

  /// Runs [body] as work new flows wait for.
  Future<void> _settle(Future<void> Function() body) => _track(body());

  /// Registers [handler] as a flow handler of the current run.
  EventHandler<E, PrintJobState> _flow<E extends PrintJobEvent>(
    Future<void> Function(E event, Emitter<PrintJobState> emit, _Run run)
    handler,
  ) => (event, emit) async {
    // Bound to the run it was requested in: a cancel while it waits drops it.
    final run = _run;
    while (_pending.isNotEmpty) {
      await Future.wait([..._pending]);
    }
    if (emit.isDone || run.ended) return;
    try {
      await handler(event, emit, run);
    } on _Stale {
      // Cancelled meanwhile: the canceller owns the state now.
    }
  };

  /// Awaits [call] unless [run] ends first. Throws [_Stale] if [run] has
  /// ended before the call, during it, or by the time it returns. Nothing
  /// of the call is kept once it settles, and an abandoned call's late
  /// error is swallowed.
  Future<T> _live<T>(_Run run, Future<T> Function() call) async {
    if (run.ended) throw const _Stale();
    final result = Completer<T>();
    void abort() {
      if (!result.isCompleted) result.completeError(const _Stale());
    }

    run.aborts.add(abort);
    try {
      call().then(
        (value) {
          if (!result.isCompleted) result.complete(value);
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!result.isCompleted) result.completeError(error, stackTrace);
        },
      );
      final value = await result.future;
      if (run.ended) throw const _Stale();
      return value;
    } finally {
      run.aborts.remove(abort);
    }
  }

  @override
  Future<void> close() async {
    await _events.cancel();
    await _teardown();
    return super.close();
  }

  // ------------------------------------------------------------ entry points

  Future<void> _onRequested(
    PrintRequested event,
    Emitter<PrintJobState> emit,
    _Run run,
  ) async {
    _job = event.job;
    _oneOffJob = null;
    if (!await _ensureReady(emit, run)) return;

    final last = _prefs.lastDevice;
    if (last == null) {
      await _showPicker(emit, run);
      return;
    }
    await _runJob(last, emit, run, fallbackToPicker: true);
  }

  Future<void> _onRecheck(
    PrintAvailabilityRechecked event,
    Emitter<PrintJobState> emit,
    _Run run,
  ) async {
    if (_job == null) return;
    if (!await _ensureReady(emit, run)) return;
    await _showPicker(emit, run);
  }

  Future<void> _onPermission(
    PrintPermissionRequested event,
    Emitter<PrintJobState> emit,
    _Run run,
  ) async {
    emit(const PrintCheckingPermission());
    final availability = await _guard(run, _transport.requestPermissions, emit);
    if (availability == null) return;
    if (availability == PrinterAvailability.ready) {
      await _showPicker(emit, run);
    } else {
      emit(_stateFor(availability));
    }
  }

  Future<void> _onOpenSettings(
    PrintOpenSettingsRequested event,
    Emitter<PrintJobState> emit,
    _Run run,
  ) async {
    await _guard(run, _transport.openAppSettings, emit);
  }

  Future<void> _onEnable(
    PrintEnableBluetoothRequested event,
    Emitter<PrintJobState> emit,
    _Run run,
  ) async {
    final enabled = await _guard(run, _transport.requestEnableBluetooth, emit);
    if (enabled == null) return;
    if (!enabled) {
      // iOS cannot prompt; Android user declined. Offer settings next.
      await _guard(run, _transport.openBluetoothSettings, emit);
      return;
    }
    if (!await _ensureReady(emit, run)) return;
    await _showPicker(emit, run);
  }

  Future<void> _onDiscovery(
    PrintDiscoveryRequested event,
    Emitter<PrintJobState> emit,
    _Run run,
  ) async {
    final current = state;
    if (current is! PrintSelectingDevice) return;
    await _guard(run, _transport.stopDiscovery, emit);
    final bonded =
        await _guard(run, _transport.bondedDevices, emit) ?? const [];
    // The picker may have been left meanwhile (device picked, failure).
    if (state is! PrintSelectingDevice || emit.isDone) return;
    // The failure that brought the user here (C3 fallback) stays visible.
    emit(
      current.copyWith(
        bonded: sortPrintersFirst(bonded),
        discovered: const [],
        discovering: true,
      ),
    );
    await _guard(run, () => _transport.startDiscovery(discoveryTimeout), emit);
  }

  Future<void> _onDeviceSelected(
    PrintDeviceSelected event,
    Emitter<PrintJobState> emit,
    _Run run,
  ) async {
    if (_job == null) return;
    await _guard(run, _transport.stopDiscovery, emit);
    await _live(run, () => _prefs.rememberDevice(event.device));
    await _runJob(event.device, emit, run, fallbackToPicker: false);
  }

  Future<void> _onTestPage(
    PrintTestPageRequested event,
    Emitter<PrintJobState> emit,
    _Run run,
  ) async {
    if (_job == null) return; // only from an open picker
    await _guard(run, _transport.stopDiscovery, emit);
    final profile = _profileFor(event.device);
    _oneOffJob = PrintJob.testPage(
      device: event.device,
      profile: profile,
      strings: _testPageStrings(),
    );
    await _runJob(event.device, emit, run, fallbackToPicker: false);
  }

  Future<void> _onProfileChanged(
    PrintProfileChanged event,
    Emitter<PrintJobState> emit,
  ) async {
    await _prefs.setProfileId(event.device.id, event.profileId);
    if (state case final PrintSelectingDevice s) {
      emit(
        s.copyWith(profiles: {...s.profiles, event.device.id: event.profileId}),
      );
    }
  }

  Future<void> _onChangePrinter(
    PrintChangePrinterRequested event,
    Emitter<PrintJobState> emit,
    _Run _,
  ) => _settle(() async {
    final run = _invalidate();
    await _teardown();
    await _showPicker(emit, run);
  });

  Future<void> _onRetry(
    PrintRetryRequested event,
    Emitter<PrintJobState> emit,
    _Run run,
  ) async {
    final current = state;
    if (current is! PrintFailed || current.device == null || _job == null) {
      return;
    }
    await _runJob(current.device!, emit, run, fallbackToPicker: false);
  }

  Future<void> _onCancelled(
    PrintCancelled event,
    Emitter<PrintJobState> emit,
  ) => _settle(() async {
    _invalidate();
    _job = null;
    await _teardown();
    emit(const PrintIdle());
  });

  Future<void> _onTransport(
    PrintTransportReported event,
    Emitter<PrintJobState> emit,
  ) async {
    final current = state;
    switch (event.event) {
      case PrinterDeviceFound(:final device):
        if (current is PrintSelectingDevice) {
          final known = {
            ...current.bonded,
            ...current.discovered,
          }.map((d) => d.id);
          if (known.contains(device.id)) return;
          emit(
            current.copyWith(
              discovered: sortPrintersFirst([...current.discovered, device]),
            ),
          );
        }
      case PrinterDiscoveryFinished():
        if (current is PrintSelectingDevice) {
          emit(current.copyWith(discovering: false));
        }
      case PrinterWriteProgress(:final sent, :final total):
        if (current is PrintSending) {
          emit(
            PrintSending(
              current.device,
              current.profile,
              sent: sent,
              total: total,
            ),
          );
        }
      case PrinterConnectionChanged(:final state, :final failure):
        if (_writing &&
            state == PrinterConnectionState.disconnected &&
            current is PrintOnDevice) {
          emit(
            PrintFailed(
              failure ?? const PrinterFailure.disconnected(),
              device: current.device,
              profile: current.profile,
            ),
          );
        }
      case PrinterAdapterChanged(:final enabled):
        if (!enabled && current is! PrintIdle) {
          await _settle(() async {
            _invalidate();
            await _teardown();
            emit(const PrintBluetoothOff());
          });
        }
    }
  }

  // ------------------------------------------------------------------ flow

  /// Permission and radio, mapped to a state when not ready.
  Future<bool> _ensureReady(Emitter<PrintJobState> emit, _Run run) async {
    emit(const PrintCheckingPermission());
    var availability = await _guard(run, _transport.availability, emit);
    if (availability == null) return false;
    if (availability == PrinterAvailability.permissionRequired) {
      availability = await _guard(run, _transport.requestPermissions, emit);
      if (availability == null) return false;
    }
    if (availability != PrinterAvailability.ready) {
      emit(_stateFor(availability));
      return false;
    }
    return true;
  }

  PrintJobState _stateFor(PrinterAvailability availability) =>
      switch (availability) {
        PrinterAvailability.ready => const PrintSelectingDevice(),
        PrinterAvailability.unsupported => const PrintUnsupported(),
        PrinterAvailability.permissionRequired => const PrintPermissionDenied(
          permanently: false,
        ),
        PrinterAvailability.permissionPermanentlyDenied =>
          const PrintPermissionDenied(permanently: true),
        PrinterAvailability.locationServicesOff => const PrintLocationOff(),
        PrinterAvailability.bluetoothOff => const PrintBluetoothOff(),
      };

  Future<void> _showPicker(
    Emitter<PrintJobState> emit,
    _Run run, {
    PrinterDevice? highlight,
    PrinterFailure? failure,
  }) async {
    if (run.ended) throw const _Stale();
    emit(
      PrintSelectingDevice(
        lastDevice: highlight ?? _prefs.lastDevice,
        failure: failure,
      ),
    );
    add(const PrintDiscoveryRequested());
  }

  /// The profile id the picker shows for [device].
  String profileIdOf(PrinterDevice device) => _profileFor(device).id;

  PrinterProfile _profileFor(PrinterDevice device) =>
      _oneOffJob?.profile ??
      _job?.profile ??
      PrinterProfile.byId(_prefs.profileIdFor(device.id));

  /// Pair if needed, render, connect, send, disconnect — reporting each step.
  /// Every await is raced against [run], so a cancel stops it at once.
  Future<void> _runJob(
    PrinterDevice device,
    Emitter<PrintJobState> emit,
    _Run run, {
    required bool fallbackToPicker,
  }) async {
    final job = _oneOffJob ?? _job;
    if (job == null) return;
    final profile = _profileFor(device);

    Future<void> fail(PrinterFailure failure) async {
      _logger?.warning('Print failed on ${device.id}: $failure');
      await _teardown();
      if (run.ended) throw const _Stale();
      if (fallbackToPicker) {
        await _showPicker(emit, run, highlight: device, failure: failure);
      } else {
        emit(PrintFailed(failure, device: device, profile: profile));
      }
    }

    try {
      if (!device.bonded) {
        emit(PrintPairing(device, profile));
        await _live(run, () => _transport.pair(device.id));
      }

      emit(PrintRendering(device, profile));
      final Uint8List bytes;
      try {
        bytes = await _live(run, () => _render(job, profile));
      } on _Stale {
        rethrow;
      } catch (error, stackTrace) {
        _logger?.error('Print render failed', error, stackTrace);
        throw const PrinterException(PrinterFailure.renderFailed());
      }
      if (emit.isDone) return;

      emit(PrintConnecting(device, profile));
      await _live(run, () => _transport.connect(device.id, connectTimeout));
      if (emit.isDone) return;

      emit(PrintSending(device, profile, total: bytes.length));
      _writing = true;
      try {
        await _live(
          run,
          () => _transport.write(
            bytes,
            chunkSize: profile.chunkSize,
            chunkDelay: Duration(milliseconds: profile.chunkDelayMs),
          ),
        );
      } finally {
        if (!run.ended) _writing = false;
      }
      if (emit.isDone) return;
      // A disconnect mid-write has already moved the state on.
      if (state is PrintFailed) return;

      await _live(run, _transport.disconnect);
      emit(PrintDone(device, profile));
    } on _Stale {
      rethrow;
    } on PrinterException catch (error) {
      if (emit.isDone) return;
      await fail(error.failure);
    } catch (error, stackTrace) {
      _logger?.error('Print job failed', error, stackTrace);
      if (emit.isDone) return;
      await fail(PrinterFailure.unknown(error.toString()));
    } finally {
      // A stale run must not clear a newer run's test page.
      if (!run.ended) _oneOffJob = null;
    }
  }

  /// Stop everything the transport may still be doing. Never throws; each
  /// step is bounded by [teardownStepTimeout]. Tracked in [_pending].
  Future<void> _teardown() {
    _writing = false;
    return _track(_teardownSteps());
  }

  Future<void> _teardownSteps() async {
    for (final step in [
      _transport.stopDiscovery,
      _transport.cancelWrite,
      _transport.disconnect,
    ]) {
      try {
        await step().timeout(teardownStepTimeout);
      } on TimeoutException {
        _logger?.warning('Print teardown step timed out');
      } catch (error) {
        _logger?.warning('Print teardown step failed: $error');
      }
    }
  }

  /// Runs a transport call within [run]; a [PrinterException] becomes
  /// [PrintFailed] and `null` is returned so the caller stops. A stale run
  /// throws [_Stale].
  Future<T?> _guard<T>(
    _Run run,
    Future<T> Function() call,
    Emitter<PrintJobState> emit,
  ) async {
    try {
      return await _live(run, call);
    } on _Stale {
      rethrow;
    } on PrinterException catch (error) {
      if (!emit.isDone) emit(_failedFrom(error.failure));
      return null;
    } catch (error, stackTrace) {
      _logger?.error('Printer transport call failed', error, stackTrace);
      if (!emit.isDone) {
        emit(_failedFrom(PrinterFailure.unknown(error.toString())));
      }
      return null;
    }
  }

  PrintJobState _failedFrom(PrinterFailure failure) => switch (failure.code) {
    PrinterFailure.codeBluetoothOff => const PrintBluetoothOff(),
    PrinterFailure.codeLocationOff => const PrintLocationOff(),
    PrinterFailure.codePermissionDenied => const PrintPermissionDenied(
      permanently: false,
    ),
    PrinterFailure.codePermissionPermanentlyDenied =>
      const PrintPermissionDenied(permanently: true),
    PrinterFailure.codeUnsupported => const PrintUnsupported(),
    _ => PrintFailed(failure),
  };
}

/// One run of the flow; [end]ed when it is cancelled.
final class _Run {
  bool ended = false;

  /// One per pending [PrintJobBloc._live] await.
  final Set<void Function()> aborts = {};

  void end() {
    ended = true;
    for (final abort in [...aborts]) {
      abort();
    }
  }
}

/// Thrown inside a flow handler whose run was cancelled.
final class _Stale implements Exception {
  const _Stale();
}

/// `EscPosEncoder.job` over a rasteriser, as the [PrintRenderer] the bloc
/// takes. Lives here so `receipt_printing` and tests share it.
PrintRenderer rendererOver(
  Future<List<Uint8List>> Function(PrintJob job, PrinterProfile profile)
  rasterize,
) =>
    (job, profile) async =>
        EscPosEncoder.job(profile, await rasterize(job, profile));

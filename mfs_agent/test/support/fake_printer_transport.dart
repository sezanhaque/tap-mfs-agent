import 'dart:async';
import 'dart:typed_data';

import 'package:agentapp/receipt_kit/core/printer/printer.dart';

import '../regression/r1_assertions.dart';

/// Appendix D printer scenarios.
enum FakePrinterScenario {
  /// P1: permission denied once, granted on the next request.
  permissionDeniedThenGranted,

  /// Permission refused for good: only Settings can fix it.
  permissionPermanentlyDenied,

  /// P2: Bluetooth off; the enable prompt turns it on.
  bluetoothOff,

  /// P3 + P7: two bonded and two discovered devices; full success with
  /// progress.
  success,

  /// P4: pairing fails on the unbonded devices.
  pairFails,

  /// P5: every connect times out.
  connectTimeout,

  /// P6: the link drops at 50 % of the write.
  disconnectMidJob,

  /// The write fails at 50 % with the link still up.
  writeFailsMidJob,
}

/// [PrinterTransport] with no Bluetooth, ported from Merchant's
/// `core/printer/fake_printer_transport.dart` (test-only here: Agent has no
/// mock mode). Writes "succeed" after a paced progress stream, scaled by
/// [speed].
///
/// Additions over Merchant: every write is recorded in [writes] (bytes,
/// chunkSize, chunkDelay) and split into [chunks] by its chunkSize; a call can
/// be held open with [hold] so a test can act mid-step; [report] pushes a
/// transport event; [enableAccepted] lets the enable prompt be declined.
class FakePrinterTransport implements PrinterTransport {
  FakePrinterTransport({
    this.scenario = FakePrinterScenario.success,
    this.speed = const Duration(milliseconds: 40),
    this.discoveryStep = const Duration(milliseconds: 600),
  });

  FakePrinterScenario scenario;

  /// Delay per progress tick on a write.
  final Duration speed;

  /// Delay between discovered devices.
  final Duration discoveryStep;

  /// What `requestEnableBluetooth` answers.
  bool enableAccepted = true;

  final StreamController<PrinterTransportEvent> _events =
      StreamController.broadcast();

  bool _permissionGranted = false;
  bool _bluetoothOn = true;
  bool _connected = false;
  bool _cancelWrite = false;
  Timer? _discovery;

  /// What the fake has been asked to do, in order, for tests. Calls with an
  /// argument are recorded as `name:arg` (e.g. `connect:<id>`, `write:<n>`).
  final List<String> calls = [];

  /// [calls] without arguments: `connect`, `write`, ...
  List<String> get callNames => [for (final c in calls) c.split(':').first];

  /// Every write, as asked.
  final List<RecordedWrite> writes = [];

  /// Every write split by its chunkSize, in order.
  final List<Uint8List> chunks = [];

  /// Bytes of the last completed write, for tests.
  Uint8List? lastWrite;

  final Map<String, Completer<void>> _holds = {};

  /// The next call named [name] (`availability`, `requestPermissions`,
  /// `bondedDevices`, `stopDiscovery`, `pair`, `connect`, `write`,
  /// `disconnect`) waits
  /// until the returned completer completes.
  Completer<void> hold(String name) => _holds[name] = Completer<void>();

  Future<void> _gate(String name) async {
    final held = _holds.remove(name);
    if (held != null) await held.future;
  }

  /// Pushes [event] as if the platform reported it.
  void report(PrinterTransportEvent event) => _events.add(event);

  static const List<PrinterDevice> bonded = [
    PrinterDevice(
      id: '00:11:22:33:44:55',
      name: 'MP58C7 Printer',
      bonded: true,
    ),
    PrinterDevice(id: '66:77:88:99:AA:BB', name: 'JBL Flip 5', bonded: true),
  ];

  static const List<PrinterDevice> nearby = [
    PrinterDevice(id: 'CC:DD:EE:FF:00:11', name: 'POS-5890', rssi: -60),
    PrinterDevice(id: '22:33:44:55:66:77', name: 'RPP02N', rssi: -71),
  ];

  @override
  Stream<PrinterTransportEvent> get events => _events.stream;

  @override
  Future<PrinterAvailability> availability() async {
    calls.add('availability');
    await _gate('availability');
    if (scenario == FakePrinterScenario.bluetoothOff && !_bluetoothOn) {
      return PrinterAvailability.bluetoothOff;
    }
    if (!_permissionGranted) return PrinterAvailability.permissionRequired;
    return _bluetoothOn
        ? PrinterAvailability.ready
        : PrinterAvailability.bluetoothOff;
  }

  @override
  Future<PrinterAvailability> requestPermissions() async {
    calls.add('requestPermissions');
    await _gate('requestPermissions');
    if (scenario == FakePrinterScenario.permissionPermanentlyDenied) {
      return PrinterAvailability.permissionPermanentlyDenied;
    }
    if (scenario == FakePrinterScenario.permissionDeniedThenGranted &&
        !_permissionGranted &&
        calls.where((c) => c == 'requestPermissions').length == 1) {
      return PrinterAvailability.permissionRequired;
    }
    _permissionGranted = true;
    if (scenario == FakePrinterScenario.bluetoothOff) {
      _bluetoothOn = false;
      return PrinterAvailability.bluetoothOff;
    }
    return PrinterAvailability.ready;
  }

  @override
  Future<bool> requestEnableBluetooth() async {
    calls.add('requestEnableBluetooth');
    if (!enableAccepted) return false;
    _bluetoothOn = true;
    _events.add(const PrinterAdapterChanged(enabled: true));
    return true;
  }

  @override
  Future<void> openAppSettings() async => calls.add('openAppSettings');

  @override
  Future<void> openBluetoothSettings() async =>
      calls.add('openBluetoothSettings');

  @override
  Future<List<PrinterDevice>> bondedDevices() async {
    calls.add('bondedDevices');
    await _gate('bondedDevices');
    return bonded;
  }

  @override
  Future<void> startDiscovery(Duration timeout) async {
    calls.add('startDiscovery');
    _discovery?.cancel();
    var index = 0;
    _discovery = Timer.periodic(discoveryStep, (timer) {
      if (index < nearby.length) {
        _events.add(PrinterDeviceFound(nearby[index++]));
      } else {
        timer.cancel();
        _discovery = null;
        _events.add(const PrinterDiscoveryFinished());
      }
    });
  }

  @override
  Future<void> stopDiscovery() async {
    calls.add('stopDiscovery');
    await _gate('stopDiscovery');
    if (_discovery != null) {
      _discovery!.cancel();
      _discovery = null;
      _events.add(const PrinterDiscoveryFinished());
    }
  }

  @override
  Future<void> pair(String deviceId) async {
    calls.add('pair:$deviceId');
    await _gate('pair');
    await Future<void>.delayed(speed * 5);
    if (scenario == FakePrinterScenario.pairFails) {
      throw const PrinterException(PrinterFailure.pairFailed());
    }
  }

  @override
  Future<void> connect(String deviceId, Duration timeout) async {
    calls.add('connect:$deviceId');
    _events.add(
      const PrinterConnectionChanged(PrinterConnectionState.connecting),
    );
    await _gate('connect');
    await Future<void>.delayed(speed * 5);
    if (scenario == FakePrinterScenario.connectTimeout) {
      _events.add(
        const PrinterConnectionChanged(
          PrinterConnectionState.failed,
          PrinterFailure.connectTimeout(),
        ),
      );
      throw const PrinterException(PrinterFailure.connectTimeout());
    }
    _connected = true;
    _events.add(
      const PrinterConnectionChanged(PrinterConnectionState.connected),
    );
  }

  @override
  Future<void> write(
    Uint8List bytes, {
    required int chunkSize,
    required Duration chunkDelay,
  }) async {
    calls.add('write:${bytes.length}');
    writes.add(
      RecordedWrite(bytes, chunkSize: chunkSize, chunkDelay: chunkDelay),
    );
    for (var i = 0; i < bytes.length; i += chunkSize) {
      chunks.add(
        Uint8List.sublistView(
          bytes,
          i,
          i + chunkSize > bytes.length ? bytes.length : i + chunkSize,
        ),
      );
    }
    if (!_connected) {
      throw const PrinterException(PrinterFailure.notConnected());
    }
    _cancelWrite = false;
    // Held after the reset so a cancelWrite meanwhile is seen below.
    await _gate('write');
    const ticks = 10;
    for (var i = 1; i <= ticks; i++) {
      await Future<void>.delayed(speed);
      if (_cancelWrite) {
        throw const PrinterException(PrinterFailure.cancelled());
      }
      if (scenario == FakePrinterScenario.disconnectMidJob && i == ticks ~/ 2) {
        _connected = false;
        _events.add(
          const PrinterConnectionChanged(
            PrinterConnectionState.disconnected,
            PrinterFailure.disconnected(),
          ),
        );
        throw const PrinterException(PrinterFailure.disconnected());
      }
      if (scenario == FakePrinterScenario.writeFailsMidJob && i == ticks ~/ 2) {
        throw const PrinterException(PrinterFailure.writeFailed());
      }
      _events.add(
        PrinterWriteProgress(
          sent: bytes.length * i ~/ ticks,
          total: bytes.length,
        ),
      );
    }
    lastWrite = bytes;
  }

  @override
  Future<void> cancelWrite() async {
    calls.add('cancelWrite');
    _cancelWrite = true;
  }

  @override
  Future<void> disconnect() async {
    calls.add('disconnect');
    await _gate('disconnect');
    if (_connected) {
      _connected = false;
      _events.add(
        const PrinterConnectionChanged(PrinterConnectionState.disconnected),
      );
    }
  }

  Future<void> dispose() async {
    _discovery?.cancel();
    await _events.close();
  }
}

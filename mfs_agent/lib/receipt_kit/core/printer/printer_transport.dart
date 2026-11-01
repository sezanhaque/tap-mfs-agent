import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import 'printer_device.dart';
import 'printer_failure.dart';

/// Whether printing can start right now, and if not, what stands in the way.
enum PrinterAvailability {
  unsupported,
  permissionRequired,
  permissionPermanentlyDenied,

  /// Android 11 and below: discovery needs location services on.
  locationServicesOff,
  bluetoothOff,
  ready,
}

enum PrinterConnectionState { disconnected, connecting, connected, failed }

/// What the native side reports while a job runs.
sealed class PrinterTransportEvent extends Equatable {
  const PrinterTransportEvent();

  @override
  List<Object?> get props => const [];
}

final class PrinterDeviceFound extends PrinterTransportEvent {
  const PrinterDeviceFound(this.device);

  final PrinterDevice device;

  @override
  List<Object?> get props => [device];
}

final class PrinterDiscoveryFinished extends PrinterTransportEvent {
  const PrinterDiscoveryFinished();
}

final class PrinterConnectionChanged extends PrinterTransportEvent {
  const PrinterConnectionChanged(this.state, [this.failure]);

  final PrinterConnectionState state;

  /// Set when [state] is [PrinterConnectionState.failed] or an unexpected
  /// [PrinterConnectionState.disconnected].
  final PrinterFailure? failure;

  @override
  List<Object?> get props => [state, failure];
}

final class PrinterWriteProgress extends PrinterTransportEvent {
  const PrinterWriteProgress({required this.sent, required this.total});

  final int sent;
  final int total;

  @override
  List<Object?> get props => [sent, total];
}

final class PrinterAdapterChanged extends PrinterTransportEvent {
  const PrinterAdapterChanged({required this.enabled});

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

/// The native Bluetooth side, transport only: permissions, adapter state,
/// discovery, bonding, connect, chunked write, disconnect. It knows nothing
/// about ESC/POS or receipts (B27). Every method throws [PrinterException]
/// on failure.
///
/// Implemented over Pigeon in `core/printer`; a fake behind the mock flag
/// runs the whole flow on emulators.
abstract interface class PrinterTransport {
  Stream<PrinterTransportEvent> get events;

  Future<PrinterAvailability> availability();

  /// Shows the system permission dialogs and answers with the state after
  /// them.
  Future<PrinterAvailability> requestPermissions();

  /// Android: the system "turn on Bluetooth" prompt; true when the radio is
  /// on afterwards. iOS cannot prompt and answers false.
  Future<bool> requestEnableBluetooth();

  Future<void> openAppSettings();

  Future<void> openBluetoothSettings();

  /// Devices already paired with the phone. Empty on iOS.
  Future<List<PrinterDevice>> bondedDevices();

  /// Reports devices through [events] until [timeout] or [stopDiscovery],
  /// then [PrinterDiscoveryFinished].
  Future<void> startDiscovery(Duration timeout);

  Future<void> stopDiscovery();

  /// Android: bonds (system PIN dialog). iOS: no-op.
  Future<void> pair(String deviceId);

  Future<void> connect(String deviceId, Duration timeout);

  /// Writes every byte, [chunkSize] at a time with [chunkDelay] between
  /// chunks, reporting [PrinterWriteProgress]. Completes once all bytes are
  /// flushed.
  Future<void> write(
    Uint8List bytes, {
    required int chunkSize,
    required Duration chunkDelay,
  });

  Future<void> cancelWrite();

  Future<void> disconnect();
}

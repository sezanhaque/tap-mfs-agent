import 'dart:async';

import 'package:flutter/services.dart';

import '../core/kit_logger.dart';
import '../core/printer/printer.dart';
import 'pigeon/printer_api.g.dart';

/// [PrinterTransport] over the Pigeon bridge (`pigeons/printer_api.dart`),
/// served by `BluetoothPrinterService` on Android. Without a native side
/// (iOS) every call surfaces as [PrinterFailure.unsupported].
///
/// A `PlatformException` becomes a [PrinterException] whose failure is
/// decoded from the stable error code; native callbacks become
/// [PrinterTransportEvent]s on [events].
class PigeonPrinterTransport implements PrinterTransport, PrinterFlutterApi {
  PigeonPrinterTransport({
    PrinterHostApi? api,
    BinaryMessenger? messenger,
    KitLogger? logger,
  }) : _api = api ?? PrinterHostApi(binaryMessenger: messenger),
       _logger = logger {
    PrinterFlutterApi.setUp(this, binaryMessenger: messenger);
  }

  final PrinterHostApi _api;
  final KitLogger? _logger;
  final StreamController<PrinterTransportEvent> _events =
      StreamController.broadcast();

  @override
  Stream<PrinterTransportEvent> get events => _events.stream;

  // ------------------------------------------------------------- host calls

  @override
  Future<PrinterAvailability> availability() =>
      _call(() async => _availability(await _api.getAvailability()));

  @override
  Future<PrinterAvailability> requestPermissions() =>
      _call(() async => _availability(await _api.requestPermissions()));

  @override
  Future<bool> requestEnableBluetooth() => _call(_api.requestEnableBluetooth);

  @override
  Future<void> openAppSettings() => _call(_api.openAppSettings);

  @override
  Future<void> openBluetoothSettings() => _call(_api.openBluetoothSettings);

  @override
  Future<List<PrinterDevice>> bondedDevices() =>
      _call(() async => (await _api.getBondedDevices()).map(_device).toList());

  @override
  Future<void> startDiscovery(Duration timeout) =>
      _call(() => _api.startDiscovery(timeout.inMilliseconds));

  @override
  Future<void> stopDiscovery() => _call(_api.stopDiscovery);

  @override
  Future<void> pair(String deviceId) => _call(() => _api.pair(deviceId));

  @override
  Future<void> connect(String deviceId, Duration timeout) =>
      _call(() => _api.connect(deviceId, timeout.inMilliseconds));

  @override
  Future<void> write(
    Uint8List bytes, {
    required int chunkSize,
    required Duration chunkDelay,
  }) => _call(() => _api.write(bytes, chunkSize, chunkDelay.inMilliseconds));

  @override
  Future<void> cancelWrite() => _call(_api.cancelWrite);

  @override
  Future<void> disconnect() => _call(_api.disconnect);

  Future<T> _call<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PlatformException catch (error, stackTrace) {
      _logger?.warning('Printer transport: ${error.code}', error, stackTrace);
      throw PrinterException(
        PrinterFailure.fromCode(error.code, error.message),
      );
    } on MissingPluginException catch (error) {
      _logger?.warning('Printer transport missing: $error');
      throw const PrinterException(PrinterFailure.unsupported());
    }
  }

  // ---------------------------------------------------------- flutter api

  @override
  Future<void> onDeviceFound(PrinterDeviceDto device) async =>
      _events.add(PrinterDeviceFound(_device(device)));

  @override
  Future<void> onDiscoveryFinished() async =>
      _events.add(const PrinterDiscoveryFinished());

  @override
  Future<void> onConnectionStateChanged(
    PrinterConnectionStateDto state,
    String? errorCode,
  ) async => _events.add(
    PrinterConnectionChanged(switch (state) {
      PrinterConnectionStateDto.disconnected =>
        PrinterConnectionState.disconnected,
      PrinterConnectionStateDto.connecting => PrinterConnectionState.connecting,
      PrinterConnectionStateDto.connected => PrinterConnectionState.connected,
      PrinterConnectionStateDto.failed => PrinterConnectionState.failed,
    }, errorCode == null ? null : PrinterFailure.fromCode(errorCode)),
  );

  @override
  Future<void> onWriteProgress(int sentBytes, int totalBytes) async =>
      _events.add(PrinterWriteProgress(sent: sentBytes, total: totalBytes));

  @override
  Future<void> onAdapterStateChanged(bool enabled) async =>
      _events.add(PrinterAdapterChanged(enabled: enabled));

  // ---------------------------------------------------------------- mapping

  static PrinterDevice _device(PrinterDeviceDto dto) => PrinterDevice(
    id: dto.id,
    name: dto.name,
    bonded: dto.bonded,
    rssi: dto.rssi,
  );

  static PrinterAvailability _availability(PrinterAvailabilityDto dto) =>
      switch (dto) {
        PrinterAvailabilityDto.unsupported => PrinterAvailability.unsupported,
        PrinterAvailabilityDto.permissionRequired =>
          PrinterAvailability.permissionRequired,
        PrinterAvailabilityDto.permissionPermanentlyDenied =>
          PrinterAvailability.permissionPermanentlyDenied,
        PrinterAvailabilityDto.locationServicesOff =>
          PrinterAvailability.locationServicesOff,
        PrinterAvailabilityDto.bluetoothOff => PrinterAvailability.bluetoothOff,
        PrinterAvailabilityDto.ready => PrinterAvailability.ready,
      };
}

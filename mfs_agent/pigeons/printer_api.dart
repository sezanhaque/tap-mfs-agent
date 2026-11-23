import 'package:pigeon/pigeon.dart';

/// Pigeon definition for the Bluetooth thermal-printer transport.
///
/// **Transport only** (B27): permissions, adapter state, discovery, bonding,
/// connect, chunked write, disconnect. ESC/POS bytes are built in Dart and
/// arrive here as one opaque `Uint8List`; native code chunks and paces them
/// on a background thread and reports progress back.
///
///  * **Android** — Bluetooth Classic, RFCOMM over the SPP UUID.
///  * **iOS** — CoreBluetooth (BLE) only; Classic-only printers are
///    invisible, which the UI states.
///
/// Errors come back as `PlatformException` whose `code` is one of the
/// stable strings `PrinterFailure` decodes (`permission-denied`,
/// `bluetooth-off`, `connect-timeout`, …).
///
/// Uses `@asyncCallback` (not `@async`) so Kotlin keeps callback signatures;
/// pigeon >=28 otherwise generates `suspend` functions.
///
/// Regenerate with:
///   dart run pigeon --input pigeons/printer_api.dart
@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/receipt_kit/platform/pigeon/printer_api.g.dart',
    dartOptions: DartOptions(),
    kotlinOut:
        'android/app/src/main/kotlin/com/trustandpay/agentapp/pigeon/PrinterApi.g.kt',
    kotlinOptions: KotlinOptions(
      package: 'com.trustandpay.agentapp.pigeon',
      errorClassName: 'PrinterFlutterError',
    ),
    // dartPackageName omitted: pigeon deduces it from pubspec.yaml (`agentapp`).
  ),
)
/// Whether printing can start, and if not, what stands in the way.
enum PrinterAvailabilityDto {
  unsupported,
  permissionRequired,
  permissionPermanentlyDenied,
  locationServicesOff,
  bluetoothOff,
  ready,
}

enum PrinterConnectionStateDto { disconnected, connecting, connected, failed }

class PrinterDeviceDto {
  PrinterDeviceDto({
    required this.id,
    this.name,
    required this.bonded,
    this.rssi,
  });

  /// MAC address on Android, peripheral UUID on iOS.
  String id;
  String? name;
  bool bonded;
  int? rssi;
}

/// Flutter → native.
@HostApi()
abstract class PrinterHostApi {
  @asyncCallback
  PrinterAvailabilityDto getAvailability();

  /// Shows the system permission dialogs; answers the state after them.
  @asyncCallback
  PrinterAvailabilityDto requestPermissions();

  /// Android: the system enable-Bluetooth prompt, true when the radio is on
  /// afterwards. iOS: false.
  @asyncCallback
  bool requestEnableBluetooth();

  void openAppSettings();

  void openBluetoothSettings();

  /// Paired devices. Empty on iOS.
  @asyncCallback
  List<PrinterDeviceDto> getBondedDevices();

  /// Reports devices through [PrinterFlutterApi.onDeviceFound] until
  /// [timeoutMs] or [stopDiscovery], then [PrinterFlutterApi.onDiscoveryFinished].
  @asyncCallback
  void startDiscovery(int timeoutMs);

  void stopDiscovery();

  /// Android: bonds (system PIN dialog) and completes once bonded. iOS: no-op.
  @asyncCallback
  void pair(String deviceId);

  @asyncCallback
  void connect(String deviceId, int timeoutMs);

  /// Writes every byte, [chunkSize] at a time with [chunkDelayMs] between
  /// chunks, on a background thread. Completes once all bytes are flushed.
  @asyncCallback
  void write(Uint8List bytes, int chunkSize, int chunkDelayMs);

  /// Stops a write (or a connect) at once by closing the connection; the
  /// pending call fails with `cancelled`. Follow with [disconnect].
  void cancelWrite();

  @asyncCallback
  void disconnect();
}

/// Native → Flutter.
@FlutterApi()
abstract class PrinterFlutterApi {
  @asyncCallback
  void onDeviceFound(PrinterDeviceDto device);

  @asyncCallback
  void onDiscoveryFinished();

  @asyncCallback
  void onConnectionStateChanged(
    PrinterConnectionStateDto state,
    String? errorCode,
  );

  @asyncCallback
  void onWriteProgress(int sentBytes, int totalBytes);

  @asyncCallback
  void onAdapterStateChanged(bool enabled);
}

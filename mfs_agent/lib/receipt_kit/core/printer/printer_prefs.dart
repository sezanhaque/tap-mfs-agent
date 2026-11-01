import 'printer_device.dart';

/// What the app remembers between sessions: the last printer used and the
/// paper profile chosen per device (C3). Implemented over SharedPreferences
/// in `core/printer`.
abstract interface class PrinterPrefs {
  PrinterDevice? get lastDevice;

  Future<void> rememberDevice(PrinterDevice device);

  Future<void> forgetDevice();

  /// The profile id chosen for [deviceId], or `null` for the default.
  String? profileIdFor(String deviceId);

  Future<void> setProfileId(String deviceId, String profileId);
}

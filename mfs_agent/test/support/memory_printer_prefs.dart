import 'package:agentapp/receipt_kit/core/printer/printer.dart';

/// In-memory [PrinterPrefs] (Merchant's `_MemoryPrefs` from
/// print_job_bloc_test.dart, shared by the bloc, contract and R1 tests).
class MemoryPrinterPrefs implements PrinterPrefs {
  PrinterDevice? _last;
  final Map<String, String> _profiles = {};

  @override
  PrinterDevice? get lastDevice => _last;

  @override
  Future<void> rememberDevice(PrinterDevice device) async => _last = device;

  @override
  Future<void> forgetDevice() async => _last = null;

  @override
  String? profileIdFor(String deviceId) => _profiles[deviceId];

  @override
  Future<void> setProfileId(String deviceId, String profileId) async =>
      _profiles[deviceId] = profileId;
}

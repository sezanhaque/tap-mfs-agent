import 'dart:async';
import 'dart:developer';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:agentapp/receipt_kit/core/printer/printer_device.dart';
import 'package:agentapp/receipt_kit/core/printer/printer_prefs.dart';

/// [PrinterPrefs] over SharedPreferences, with Merchant's keys and the logic
/// of Merchant's `PrefsPrinterPrefs`.
///
/// On construction the old Agent key [legacyMacKey] is migrated: its MAC
/// becomes the last device (bonded, no name) unless one is already
/// remembered, and the old key is removed.
class AgentPrinterPrefs implements PrinterPrefs {
  AgentPrinterPrefs(this._prefs) {
    _migrate();
  }

  final SharedPreferences _prefs;

  static const String lastDeviceIdKey = 'APP_PRINTER_LAST_DEVICE_ID';
  static const String lastDeviceNameKey = 'APP_PRINTER_LAST_DEVICE_NAME';
  static const String lastDeviceBondedKey = 'APP_PRINTER_LAST_DEVICE_BONDED';
  static String profileKey(String deviceId) => 'APP_PRINTER_PROFILE_$deviceId';

  /// Written by the old printer picker.
  static const String legacyMacKey = 'printer_mac_address';

  // SharedPreferences updates its cache synchronously, so reads right after
  // construction already see the migration; the disk writes finish later.
  // A failed disk write is logged by type only and never left unhandled.
  void _migrate() {
    if (!_prefs.containsKey(legacyMacKey)) return;
    final mac = _prefs.getString(legacyMacKey) ?? '';
    final writes = <Future<bool>>[
      if (mac.isNotEmpty && !_prefs.containsKey(lastDeviceIdKey)) ...[
        _prefs.setString(lastDeviceIdKey, mac),
        _prefs.setBool(lastDeviceBondedKey, true),
      ],
      _prefs.remove(legacyMacKey),
    ];
    unawaited(
      Future.wait(writes).then<void>(
        (_) {},
        onError: (Object error) =>
            log('Printer prefs migration failed: ${error.runtimeType}'),
      ),
    );
  }

  @override
  PrinterDevice? get lastDevice {
    final id = _prefs.getString(lastDeviceIdKey);
    if (id == null || id.isEmpty) return null;
    return PrinterDevice(
      id: id,
      name: _prefs.getString(lastDeviceNameKey),
      bonded: _prefs.getBool(lastDeviceBondedKey) ?? false,
    );
  }

  @override
  Future<void> rememberDevice(PrinterDevice device) async {
    await _prefs.setString(lastDeviceIdKey, device.id);
    final name = device.name;
    if (name == null) {
      await _prefs.remove(lastDeviceNameKey);
    } else {
      await _prefs.setString(lastDeviceNameKey, name);
    }
    await _prefs.setBool(lastDeviceBondedKey, device.bonded);
  }

  @override
  Future<void> forgetDevice() async {
    await _prefs.remove(lastDeviceIdKey);
    await _prefs.remove(lastDeviceNameKey);
    await _prefs.remove(lastDeviceBondedKey);
  }

  @override
  String? profileIdFor(String deviceId) =>
      _prefs.getString(profileKey(deviceId));

  @override
  Future<void> setProfileId(String deviceId, String profileId) =>
      _prefs.setString(profileKey(deviceId), profileId);
}

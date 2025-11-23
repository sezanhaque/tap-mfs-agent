import 'dart:convert';
import 'dart:io';
import 'package:agentapp/util/app_constants.dart';
import 'package:android_id/android_id.dart';
import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// Service to get a unique device identifier
///
/// This service generates a unique device ID based on platform-specific identifiers.
///
/// On Android, it uses the Android ID, and on iOS, it uses the Identifier for Vendor (IDFV).
///
/// Example usage:
/// ```dart
/// String deviceId = await DeviceIdentifierService.getId();
/// ```
///
/// The generated device ID is hashed using SHA-256 and truncated to 15 characters
/// for consistency and privacy.
///
/// The device ID is cached in shared preferences to avoid regenerating it on subsequent calls.
///
/// @author: Sayedul Haque Sarker, [sezansarker@gmail.com]
class DeviceIdentifierService {
  DeviceIdentifierService._();

  static final DeviceIdentifierService _instance = DeviceIdentifierService._();

  factory DeviceIdentifierService() => _instance;

  static const _prefsKey = AppConstants.DEVICE_ID;
  static const _androidIdPlugin = AndroidId();
  static final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  SharedPreferences? _prefs;
  String? _cachedDeviceId;

  Future<SharedPreferences> get _sharedPrefs async {
    _prefs ??= Get.find<SharedPreferences>();
    return _prefs!;
  }

  static Future<String> getId() async =>
      await DeviceIdentifierService()._getOrCreateId();

  Future<String> _getOrCreateId() async {
    if (_cachedDeviceId != null && _cachedDeviceId!.isNotEmpty) {
      return _cachedDeviceId!;
    }

    final prefs = await _sharedPrefs;

    final cached = prefs.getString(_prefsKey);
    if (cached != null && cached.isNotEmpty) {
      _cachedDeviceId = cached;
      return cached;
    }

    String? rawId;

    try {
      if (Platform.isAndroid) {
        rawId = await _androidIdPlugin.getId();
        debugPrint('Android Device ID: $rawId');
      } else if (Platform.isIOS) {
        final ios = await _deviceInfo.iosInfo;
        rawId = ios.identifierForVendor;
      }
    } catch (_) {}

    rawId ??= const Uuid().v4();

    debugPrint('Raw Device ID before hashing: $rawId');

    final fullHash = sha256.convert(utf8.encode(rawId)).toString();
    final hashed = fullHash.substring(0, 15);

    debugPrint('Hashed Device ID: $hashed');

    await prefs.setString(_prefsKey, hashed);
    _cachedDeviceId = hashed;
    return hashed;
  }
}

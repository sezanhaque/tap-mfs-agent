import 'dart:async';
import 'package:flutter/services.dart';

import 'app_constants.dart';

/// This class provides utility methods to check the security status of an Android device.
///
/// It uses platform channels to invoke native Android code for root detection.
///
/// Methods:
/// - [isRooted]: Returns true if the device is rooted (aggregate check); false otherwise.
/// - [isRootedDetailed]: Returns a detailed map containing individual detection flags.
/// - [isEmulator]: Returns true if the device is an emulator; false otherwise.
/// - [isDebugBuild]: Returns true if the app is running in debug mode; false otherwise.
/// - [isAdbEnabled]: Returns true if ADB (Android Debug Bridge) is enabled; false otherwise.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class SecurityUtils {
  static const MethodChannel _channel =
      MethodChannel('${AppConstants.APP_PACKAGE_NAME}/security_utils');

  /// Returns true if the device is rooted (aggregate check); false otherwise.
  static Future<bool> isRooted() async {
    try {
      final result = await _channel.invokeMethod('isRooted');
      if (result is bool) return result;

      if (result is Map && result['isRooted'] is bool) {
        return result['isRooted'];
      }

      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Returns a detailed map containing individual detection flags.
  static Future<Map<String, dynamic>> isRootedDetailed() async {
    try {
      final result = await _channel.invokeMethod('isRootedDetailed');
      if (result is Map) {
        return Map<String, dynamic>.from(result);
      }
      return {"isRooted": result == true};
    } on PlatformException catch (e) {
      return {"isRooted": false, "error": e.message};
    }
  }

  /// Returns true if the device is an emulator; false otherwise.
  static Future<bool> isEmulator() async {
    try {
      final result = await _channel.invokeMethod('isEmulator');
      if (result is bool) return result;
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Returns true if the app is running in debug mode; false otherwise.
  static Future<bool> isDebugBuild() async {
    try {
      final result = await _channel.invokeMethod('isDebugBuild');
      if (result is bool) return result;
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Returns true if ADB (Android Debug Bridge) is enabled; false otherwise.
  static Future<bool> isAdbEnabled() async {
    try {
      final result = await _channel.invokeMethod('isAdbEnabled');
      if (result is bool) return result;
      return false;
    } on PlatformException {
      return false;
    }
  }
}

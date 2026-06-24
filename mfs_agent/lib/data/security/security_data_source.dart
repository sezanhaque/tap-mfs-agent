import 'package:flutter/services.dart';

import '../../util/app_constants.dart';

/// Thin platform-channel wrapper over the native `SecurityUtilsService`.
///
/// One round trip ([evaluate]) returns every detection flag. Individual
/// getters remain for callers that need a single check.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class SecurityDataSource {
  static const MethodChannel _channel =
      MethodChannel('${AppConstants.APP_PACKAGE_NAME}/security_utils');

  /// Runs every native detector. Returns a flat flag map; on platform failure
  /// returns an empty map (the caller treats missing flags as false).
  Future<Map<String, bool>> evaluate() async {
    try {
      final result = await _channel.invokeMethod('evaluateSecurity');
      if (result is Map) {
        final out = <String, bool>{};
        result.forEach((key, value) {
          if (value is bool) out['$key'] = value;
        });
        return out;
      }
      return const {};
    } on PlatformException {
      return const {};
    }
  }

  Future<bool> _boolCall(String method) async {
    try {
      final result = await _channel.invokeMethod(method);
      return result is bool && result;
    } on PlatformException {
      return false;
    }
  }

  Future<bool> isRooted() => _boolCall('isRooted');

  Future<bool> isEmulator() => _boolCall('isEmulator');

  Future<bool> isDebugBuild() => _boolCall('isDebugBuild');

  Future<bool> isDebuggerAttached() => _boolCall('isDebuggerAttached');

  Future<bool> isAdbEnabled() => _boolCall('isAdbEnabled');

  Future<bool> isTampered() => _boolCall('isTampered');

  Future<bool> isHooked() => _boolCall('isHooked');

  /// Opens the device Developer Options so the user can disable USB debugging.
  Future<bool> openDeveloperSettings() => _boolCall('openDeveloperSettings');

  /// Detailed root sub-flags (su paths, su command, rootbeer, emulator).
  Future<Map<String, dynamic>> isRootedDetailed() async {
    try {
      final result = await _channel.invokeMethod('isRootedDetailed');
      if (result is Map) return Map<String, dynamic>.from(result);
      return {'isRooted': result == true};
    } on PlatformException catch (e) {
      return {'isRooted': false, 'error': e.message};
    }
  }
}

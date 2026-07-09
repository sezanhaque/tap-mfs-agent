import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../util/app_constants.dart';

/// Thin platform-channel wrapper over the native `SecurityUtilsService`.
///
/// One round trip ([evaluate]) returns every detection flag. Individual
/// getters remain for callers that need a single check.
///
/// Platform-guarded: on iOS/web every call is a benign no-op (the detections
/// are Android concepts; iOS hardening is a separate track) so the app
/// compiles and runs there without a channel counterpart.
///
/// Failure policy (no silent swallowing): a [PlatformException] is rethrown on
/// debug builds so device-specific quirks surface immediately; on release the
/// native side has already latched the corresponding risk signal
/// (`detectionErrors` / `a11yScanErrored`), so degrading to the benign default
/// here never masks the failure from the backend.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class SecurityDataSource {
  static const MethodChannel _channel =
      MethodChannel('${AppConstants.APP_PACKAGE_NAME}/security_utils');

  static bool get _unsupportedPlatform => kIsWeb || !Platform.isAndroid;

  /// Runs every native detector. Returns a flat flag map; on platform failure
  /// returns an empty map (the caller treats missing flags as false).
  Future<Map<String, bool>> evaluate() async {
    if (_unsupportedPlatform) return const {};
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
      if (kDebugMode) rethrow;
      return const {};
    }
  }

  Future<bool> _boolCall(String method) async {
    if (_unsupportedPlatform) return false;
    try {
      final result = await _channel.invokeMethod(method);
      return result is bool && result;
    } on PlatformException {
      if (kDebugMode) rethrow;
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

  /// Opens the Accessibility settings so the user can disable a flagged service.
  Future<bool> openAccessibilitySettings() =>
      _boolCall('openAccessibilitySettings');

  /// Detailed root sub-flags (su paths, su command, rootbeer, emulator).
  Future<Map<String, dynamic>> isRootedDetailed() async {
    if (_unsupportedPlatform) return const {'isRooted': false};
    try {
      final result = await _channel.invokeMethod('isRootedDetailed');
      if (result is Map) return Map<String, dynamic>.from(result);
      return {'isRooted': result == true};
    } on PlatformException catch (e) {
      if (kDebugMode) rethrow;
      return {'isRooted': false, 'error': e.message};
    }
  }
}

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../helper/route_helper.dart';
import '../../util/app_constants.dart';

/// Drives the native sensitive-screen guard (FLAG_SECURE + overlay defense) off
/// GetX routing.
///
/// The Flutter analog of the Customer App wiring `SensitiveScreenGuard` from
/// `BaseActivity` / `BasePinFragment`: instead of per-screen hooks, GetX's
/// `routingCallback` reports every navigation and we toggle the native guard for
/// the sensitive routes in [RouteHelper.sensitiveRoutePaths].
///
/// Android-only; a safe no-op on iOS/web (overlay + FLAG_SECURE are Android
/// concepts). Debounced so we only cross the channel on an actual state change.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class SensitiveScreenService extends GetxService with WidgetsBindingObserver {
  static const MethodChannel _channel =
      MethodChannel('${AppConstants.APP_PACKAGE_NAME}/screen_guard');

  bool _active = false;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  /// Called from `GetMaterialApp.routingCallback` on every navigation.
  void onRouteChanged(String? route) {
    if (kIsWeb || !Platform.isAndroid || route == null) return;
    // Route may carry a query string (e.g. '/sign-in?mobile=x'); match on path.
    final path = Uri.parse(route).path;
    _apply(RouteHelper.sensitiveRoutePaths.contains(path));
  }

  Future<void> _apply(bool active) async {
    if (active == _active) return; // debounce to real transitions
    _active = active;
    try {
      await _channel.invokeMethod('setSensitive', active);
    } on PlatformException catch (e) {
      // Guard degraded, nothing to recover locally; surface in debug.
      if (kDebugMode) {
        print('====> SensitiveScreen setSensitive failed: ${e.code} ${e.message}');
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Re-assert on resume: an activity recreated in the background may have lost
    // the window flag (the native side also re-asserts on reattach, belt-and-braces).
    if (state == AppLifecycleState.resumed && _active) {
      _channel.invokeMethod('setSensitive', true).catchError((_) => null);
    }
  }
}

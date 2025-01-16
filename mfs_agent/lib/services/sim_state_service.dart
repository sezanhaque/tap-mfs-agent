import 'dart:developer';

import 'package:flutter/services.dart';

class SimStateService {
  static const _channel =
      MethodChannel('sim_state_listener');
  static const String TAG = "SimStateService";

  // Listen for SIM state changes
  static void listenSimStateChanges(
      Function(Map<String, dynamic>) onSimStateChanged) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == "onSimStateChanged") {
        onSimStateChanged(Map<String, dynamic>.from(call.arguments));

        log("SimStateService: onSimStateChanged: $call.arguments", name: TAG);
      }
    });
  }

  // Get initial SIM states
  static Future<Map<String, dynamic>> getSimStates() async {
    try {
      final result =
          await _channel.invokeMethod<Map<dynamic, dynamic>>('getSimStates');
      log("SimStateService: getSimStates: $result", name: TAG);

      return Map<String, dynamic>.from(result!);
    } catch (e) {
      return {"simStates": [], "hasSim": false, "error": e.toString()};
    }
  }
}

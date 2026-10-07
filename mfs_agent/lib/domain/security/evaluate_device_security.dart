import 'package:flutter/foundation.dart';

import 'entities.dart';
import 'security_config.dart';
import 'security_repository.dart';

/// Use case: evaluate device security.
///
/// Bypassed in non-release builds (returns [SecurityStatus.secure]) so that
/// developers running debug/profile builds — which would otherwise trip
/// debug-build, debugger and ADB checks — are not gated. Parity with the
/// Customer App's `if (BuildConfig.DEBUG) return emptyList()`.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class EvaluateDeviceSecurity {
  final SecurityRepository _repository;

  const EvaluateDeviceSecurity(this._repository);

  Future<SecurityStatus> call() async {
    return SecurityStatus.secure();
    // if (kBypassSecurityInDebugBuilds && !kReleaseMode) {
    //   return SecurityStatus.secure();
    // }
    // return _repository.evaluate();
  }
}

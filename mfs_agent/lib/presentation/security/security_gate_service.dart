import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/security/security_data_source.dart';
import '../../domain/security/entities.dart';
import '../../domain/security/evaluate_device_security.dart';
import '../gate/gate_coordinator.dart';

/// Permanent service that runs the startup security evaluation and exposes the
/// gate state. The gate UI is hosted by `GateHost` as an overlay above the
/// Navigator, so it survives navigation; this service only owns state.
///
/// * Evaluates at startup and again on every app resume.
/// * BLOCKING findings (root, emulator, debug build, debugger, tamper, hook):
///   non-dismissible, no path forward.
/// * RECOVERABLE findings (ADB, blacklisted accessibility service): user
///   disables it and retries; we re-evaluate.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class SecurityGateService extends GetxService with WidgetsBindingObserver {
  final EvaluateDeviceSecurity _evaluate;
  final SecurityDataSource _dataSource;

  SecurityGateService({
    required EvaluateDeviceSecurity evaluate,
    required SecurityDataSource dataSource,
  })  : _evaluate = evaluate,
        _dataSource = dataSource;

  /// Current status, observed by the gate overlay. Null until first evaluation.
  final Rxn<SecurityStatus> status = Rxn<SecurityStatus>();

  /// True while a re-evaluation is running (drives the Retry spinner).
  final RxBool checking = false.obs;

  bool _evaluating = false;

  /// True when the gate should be shown.
  bool get isGated {
    final s = status.value;
    return s != null && !s.isSecure;
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => evaluate());
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) evaluate();
  }

  /// Runs the evaluation and updates gate state.
  Future<void> evaluate() async {
    if (_evaluating) return;
    _evaluating = true;
    checking.value = true;
    try {
      final result = await _evaluate();
      status.value = result;
      GateCoordinator.instance.setSecurityActive(!result.isSecure);
    } finally {
      checking.value = false;
      _evaluating = false;
    }
  }

  /// Retry from the RECOVERABLE gate.
  Future<void> retry() => evaluate();

  /// Opens the device Developer Options (RECOVERABLE / ADB flow).
  Future<void> openDeveloperSettings() => _dataSource.openDeveloperSettings();

  /// Opens the Accessibility settings (RECOVERABLE / accessibility flow).
  Future<void> openAccessibilitySettings() =>
      _dataSource.openAccessibilitySettings();
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../domain/connectivity/check_reachability.dart';
import '../../domain/connectivity/reachability_repository.dart';
import '../gate/gate_coordinator.dart';

/// Permanent service that owns the global no-internet (and VPN) gate state.
///
/// Authority model: transport-up (connectivity_plus) is only a TRIGGER; an
/// active probe to neutral endpoints decides online/offline. Probes run on
/// exactly three triggers — connectivity change, app resume, and Retry — with
/// NO periodic polling.
///
/// The gate UI is hosted by `GateHost` as an overlay above the Navigator, so it
/// survives navigation; this service only owns state.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class ConnectivityGateService extends GetxService with WidgetsBindingObserver {
  final CheckReachability _checkReachability;
  final ReachabilityRepository _repository;

  ConnectivityGateService({
    required CheckReachability checkReachability,
    required ReachabilityRepository repository,
  })  : _checkReachability = checkReachability,
        _repository = repository;

  /// True only when a probe confirms real internet. Optimistically online.
  final RxBool isOnline = true.obs;

  /// True while a VPN transport is active (drives the VPN overlay).
  final RxBool vpnActive = false.obs;

  /// True while a probe is running (drives the Retry spinner).
  final RxBool checking = false.obs;

  static const Duration _debounce = Duration(milliseconds: 400);
  static const Duration _minVisibleChecking = Duration(milliseconds: 1000);

  StreamSubscription<ConnectivitySignal>? _triggerSub;
  Timer? _debounceTimer;
  int _probeToken = 0;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);

    // Single connectivity listener. TRIGGER only — debounced before probing.
    _triggerSub = _repository.triggers().listen(_onSignal);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      vpnActive.value = (await _repository.currentSignal()).vpn;
      probe();
    });
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _triggerSub?.cancel();
    _debounceTimer?.cancel();
    _repository.dispose();
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Trigger (b): re-probe on foreground; connection may have changed while bg.
    if (state == AppLifecycleState.resumed) probe();
  }

  void _onSignal(ConnectivitySignal signal) {
    vpnActive.value = signal.vpn;
    // Trigger (a): connectivity change, debounced to avoid flapping storms.
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounce, probe);
  }

  /// Runs the authoritative probe and updates state. Trigger (c) Retry calls
  /// this with [minVisible] so the spinner doesn't flash.
  Future<void> probe({bool minVisible = false}) async {
    final token = ++_probeToken;
    checking.value = true;
    final started = DateTime.now();
    try {
      final reachable = await _checkReachability();
      if (minVisible) {
        final elapsed = DateTime.now().difference(started);
        final remaining = _minVisibleChecking - elapsed;
        if (remaining > Duration.zero) await Future.delayed(remaining);
      }
      // Ignore stale probe results superseded by a newer probe.
      if (token != _probeToken) return;
      isOnline.value = reachable;
      GateCoordinator.instance.setInternetActive(!reachable);
    } finally {
      if (token == _probeToken) checking.value = false;
    }
  }

  /// Trigger (c): Retry button.
  Future<void> retry() => probe(minVisible: true);

  /// Back-compat shim for the old `updateInternetConnection()` API client call:
  /// a null-body API error re-checks reachability.
  void updateInternetConnection() => probe();
}

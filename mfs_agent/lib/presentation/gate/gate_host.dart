import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app_update/app_update_gate_overlay.dart';
import '../app_update/app_update_gate_service.dart';
import '../connectivity/connectivity_gate_service.dart';
import '../connectivity/no_internet_dialog.dart';
import '../connectivity/vpn_dialog.dart';
import '../security/security_gate_service.dart';
import '../security/security_gate_dialog.dart';

/// Hosts the security / app-update / no-internet / VPN gates as an overlay
/// ABOVE the Navigator, injected via `GetMaterialApp.builder`. Because it sits
/// above the Navigator, route changes (`offAllNamed`, push/pop) can never
/// remove a gate.
///
/// Precedence (security wins): security → app update (force update /
/// maintenance) → no-internet → VPN. While any gate is up, the system back
/// button is blocked by a root [PopScope].
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class GateHost extends StatelessWidget {
  final Widget child;

  const GateHost({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final security = Get.find<SecurityGateService>();
    final appUpdate = Get.find<AppUpdateGateService>();
    final connectivity = Get.find<ConnectivityGateService>();

    return Obx(() {
      final Widget? overlay;
      if (security.isGated) {
        overlay = const SecurityGateOverlay();
      } else if (appUpdate.gate.value case final gate?) {
        overlay = AppUpdateGateOverlay(gate: gate);
      } else if (!connectivity.isOnline.value) {
        overlay = const NoInternetOverlay();
      } else if (connectivity.vpnActive.value) {
        overlay = const VpnOverlay();
      } else {
        overlay = null;
      }

      return PopScope(
        canPop: overlay == null,
        child: Stack(
          children: [
            child,
            if (overlay != null) Positioned.fill(child: overlay),
          ],
        ),
      );
    });
  }
}

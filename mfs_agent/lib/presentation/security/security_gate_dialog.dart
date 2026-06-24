import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../helper/colors_utils.dart';
import '../../helper/ui_utils.dart';
import '../../domain/security/entities.dart';
import 'security_gate_service.dart';

/// Translation-key pair for a threat.
class _ThreatStrings {
  final String titleKey;
  final String descKey;
  const _ThreatStrings(this.titleKey, this.descKey);
}

const Map<SecurityThreat, _ThreatStrings> _threatStrings = {
  SecurityThreat.root:
      _ThreatStrings('security_root_title', 'security_root_desc'),
  SecurityThreat.emulator:
      _ThreatStrings('security_emulator_title', 'security_emulator_desc'),
  SecurityThreat.debugBuild:
      _ThreatStrings('security_debug_title', 'security_debug_desc'),
  SecurityThreat.debuggerAttached:
      _ThreatStrings('security_debugger_title', 'security_debugger_desc'),
  SecurityThreat.adbEnabled:
      _ThreatStrings('security_adb_title', 'security_adb_desc'),
  // SecurityThreat.tamper:
  //     _ThreatStrings('security_tamper_title', 'security_tamper_desc'),
  // SecurityThreat.hook:
  //     _ThreatStrings('security_hook_title', 'security_hook_desc'),
};

/// Full-screen security gate overlay. Hosted by `GateHost` above the Navigator
/// (not a route), so navigation cannot remove it. Renders reactively from
/// [SecurityGateService.status]; back-press is blocked by `GateHost`.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class SecurityGateOverlay extends StatelessWidget {
  const SecurityGateOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final service = Get.find<SecurityGateService>();

    return Material(
      color: Colors.white,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Obx(() {
              final status = service.status.value;
              if (status == null || status.isSecure) {
                return const SizedBox.shrink();
              }
              final blocking = status.hasBlocking;
              final findings = status.visibleFindings;

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    blocking ? Icons.gpp_bad : Icons.gpp_maybe,
                    color: blocking ? ErrorColor : Yellow400,
                    size: 72,
                  ),
                  SpaceVerticalMedium(),
                  Text(
                    (blocking
                            ? 'security_gate_title_blocking'
                            : 'security_gate_title_recoverable')
                        .tr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SpaceVerticalMedium(),
                  ...findings.map(_findingTile),
                  if (!blocking) ...[
                    SpaceVerticalSmall(),
                    Text(
                      'security_adb_instruction'.tr,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: SubTextColor),
                    ),
                    SpaceVerticalMedium(),
                    _recoverableActions(service),
                  ],
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _findingTile(SecurityFinding f) {
    final strings = _threatStrings[f.threat]!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Text(
            strings.titleKey.tr,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          SpaceVerticalVerySmall(),
          Text(
            strings.descKey.tr,
            textAlign: TextAlign.center,
            style: const TextStyle(color: SubTextColor),
          ),
        ],
      ),
    );
  }

  Widget _recoverableActions(SecurityGateService service) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: PrimaryColor,
              foregroundColor: BtnTextColor,
            ),
            onPressed: service.openDeveloperSettings,
            child: Text('security_open_settings'.tr),
          ),
        ),
        SpaceVerticalSmall(),
        Obx(
          () => SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: service.checking.value ? null : service.retry,
              child: service.checking.value
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text('retry'.tr),
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

import '../../helper/ui_utils.dart';
import '../../util/image_constants.dart';
import '../../view/commonComponents/custom_dialog.dart';

/// Full-screen VPN-detected overlay. Preserved from the legacy network
/// controller; hosted by `GateHost` above the Navigator while a VPN transport
/// is active.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class VpnOverlay extends StatelessWidget {
  const VpnOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black54,
      child: Center(
        child: AppDialog(
          isDismissible: false,
          child: Container(
            color: Colors.white,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Lottie.asset(
                    ImageConstants.vpn_detected,
                    fit: BoxFit.scaleDown,
                    width: 200,
                    height: 250,
                    alignment: const Alignment(0, 0),
                    repeat: true,
                  ),
                  SpaceVerticalSmall(),
                  Text('vpn_detected'.tr),
                  SpaceVerticalMedium(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

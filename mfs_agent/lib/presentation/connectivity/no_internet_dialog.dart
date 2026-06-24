import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../helper/ui_utils.dart';
import '../../util/image_constants.dart';
import '../../view/commonComponents/custom_dialog.dart';
import 'connectivity_gate_service.dart';

/// Full-screen no-internet overlay. Hosted by `GateHost` above the Navigator
/// (not a route), so it survives navigation and resume; clears automatically
/// when a probe confirms internet (`isOnline -> true`). Back-press blocked by
/// `GateHost`.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class NoInternetOverlay extends StatelessWidget {
  const NoInternetOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final service = Get.find<ConnectivityGateService>();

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
                  Image.asset(ImageConstants.NO_INTERNET, fit: BoxFit.fitWidth),
                  SpaceVerticalSmall(),
                  Text(
                    'no_internet'.tr,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SpaceVerticalSmall(),
                  Text('no_internet_message'.tr, textAlign: TextAlign.center),
                  SpaceVerticalMedium(),
                  Obx(
                    () => TextButton(
                      onPressed: service.checking.value ? null : service.retry,
                      child: service.checking.value
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text('retry'.tr),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

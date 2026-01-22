import 'dart:async';
import 'package:agentapp/controller/add_money_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/card.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

/// This class is used to handle the OTP related functionalities.
///
/// It includes methods:
/// - to start the timer,
/// - to get the remaining time,
/// - to initialize the SMS listeners,
/// - to register the otp numbers,
/// - filter the otp code from the message,
/// - handle the otp submission.
/// - to show the otp expired dialog.
/// - to show the otp decline message dialog.
class AddMoneyOtpController extends GetxController {
  final AddMoneyController addMoneyController = Get.find<AddMoneyController>();

  RxInt remainingTime = AppConstants.CHECK_USER_OTP_TIMEOUT.obs;
  RxBool isTimeOut = false.obs;
  late Timer _timer;

  @override
  void onInit() {
    super.onInit();
    startTimer();
  }

  @override
  void onClose() {
    _timer.cancel();
    super.onClose();
  }

  /// This method is used to start the timer.
  ///
  /// It sets the remaining time to the timeout value and starts the timer.
  void startTimer() {
    _timer = Timer.periodic(Duration(seconds: 1), (Timer timer) {
      if (remainingTime.value > 0) {
        remainingTime.value--;
      } else {
        timer.cancel();
        isTimeOut.value = true;
        showOtpExpiredDialog();
      }
    });
  }

  /// This method is used to get the remaining time in minutes and seconds.
  ///
  /// It returns the remaining time in the format of "mm:ss".
  String getRemainingTime() {
    int minutes = remainingTime.value ~/ 60;
    int seconds = remainingTime.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// This method is used to show the otp expired dialog.
  void showOtpExpiredDialog() {
    Get.dialog(
      PopScope(
        onPopInvokedWithResult: (didPop, result) => () async {
          if (didPop) {
            Get.back();
            return;
          }
        },
        child: AppDialog(
          isDismissible: false,
          padding: EdgeInsets.only(top: 10),
          child: Container(
            constraints: BoxConstraints(
              minHeight: 100,
              minWidth: double.infinity,
            ),
            child: Column(
              children: [
                SvgPicture.asset(
                  ImageConstants.TRNS_ALERT,
                  height: 125,
                  fit: BoxFit.fitHeight,
                ),
                SpaceVerticalMedium(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text("otp_expired".tr, textAlign: TextAlign.center),
                ),
                SpaceVerticalMedium(),
                GestureDetector(
                  onTap: () {
                    addMoneyController.otp.value = "";
                    Get.back(closeOverlays: true);
                  },
                  child: CardWrap(
                    cardWidth: double.maxFinite,
                    cardHeight: 51,
                    color: ErrorColor,
                    child: Center(
                      child: Text(
                        "try_again".tr,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: Dimensions.FONT_SIZE_LARGE,
                          color: BtnTextColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }
}

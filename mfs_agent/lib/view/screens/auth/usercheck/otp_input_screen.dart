import 'package:agentapp/controller/otp_controller.dart';
import 'package:agentapp/controller/user_status_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/view/commonComponents/custom_icon_button.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../../helper/app_utlis.dart';

/// This is the screen where the user enters the OTP sent to their phone number.
class OtpInputScreen extends StatelessWidget {
  final OtpController otpController = Get.put(OtpController());
  final UserStatusController userStatusController =
      Get.find<UserStatusController>();

  OtpInputScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<UserStatusController>(
        initState: (_) {
          userStatusController.otp.value = "";
        },
        builder: (userStatusController) {
          return Scaffold(
            resizeToAvoidBottomInset: true,
            body: PopScope(
              onPopInvokedWithResult: (didPop, result) => () async {
                if (didPop) {
                  Get.offAllNamed(RouteHelper.getPinInputRoute());
                  return;
                }
              },
              child: Container(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: AppLeftPadding,
                    right: AppRightPadding,
                    top: 20,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomIconButton(
                            icon: Icons.arrow_back,
                            onPressed: () {
                              Get.offAllNamed(RouteHelper.getPinInputRoute());
                            },
                          ),
                          SizedBox(height: 20),
                          Text(
                            'input_otp_message'.tr,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w300,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 20),
                          PinCodeTextField(
                            enabled: true,
                            readOnly: !otpController.checkFieldsDisabled(),
                            appContext: context,
                            length: 6,
                            animationType: AnimationType.fade,
                            pinTheme: PinTheme(
                              shape: PinCodeFieldShape.box,
                              borderRadius: BorderRadius.circular(10),
                              fieldHeight: SizeConfig.screenHeight! * 0.07,
                              fieldWidth:
                                  (SizeConfig.screenWidth! - (40 + 150)) / 4,
                              activeColor: Colors.grey.withOpacity(.5),
                              selectedColor:
                                  !otpController.checkFieldsDisabled()
                                  ? Colors.grey.withOpacity(0.2)
                                  : PrimaryColor,
                              inactiveColor: Colors.grey.withOpacity(0.5),
                              disabledColor: Colors.grey.withOpacity(0.2),
                              inactiveFillColor: Colors.white,
                              activeFillColor: Colors.white,
                              selectedFillColor:
                                  !otpController.checkFieldsDisabled()
                                  ? Colors.grey.withOpacity(0.1)
                                  : Colors.white,
                            ),
                            animationDuration: Duration(milliseconds: 300),
                            backgroundColor: Colors.white,
                            enableActiveFill: true,
                            enablePinAutofill: true,
                            keyboardType: TextInputType.number,
                            boxShadows: [ShadowMedium],
                            controller: otpController.otpTextController,
                            onChanged: (value) {
                              print("PinCodeTextField value changed: $value");
                              userStatusController.otp.value = value;
                              otpController.otpTextController.text = value;
                            },
                            onCompleted: (v) {
                              print("PinCodeTextField value completed: $v");
                              userStatusController.otp.value = v;
                              otpController.otpTextController.text = v;
                            },
                            beforeTextPaste: (text) {
                              print("Allowing to paste $text");
                              return false;
                            },
                          ),
                          SizedBox(height: 35),
                          Obx(
                            () => Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  otpController.getRemainingTime(),
                                  style: TextStyle(fontSize: 16),
                                ),
                                SpaceHorizontalSmall(),
                                otpController.remainingTime.value > 0
                                    ? SizedBox(
                                        height: 14,
                                        width: 14,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                PrimaryColor,
                                              ),
                                        ),
                                      )
                                    : SizedBox(),
                              ],
                            ),
                          ),
                          SizedBox(height: 30),
                        ],
                      ),
                      Obx(
                        () => Padding(
                          padding: EdgeInsets.only(
                            bottom:
                                SizeConfig.screenHeight! * FooterTextPadding,
                          ),
                          child: otpController.isLoading.value
                              ? Center(child: CircularProgressIndicator())
                              : FooterButton(
                                  title: 'next'.tr,
                                  onPress:
                                      userStatusController.otp.value.length == 6
                                      ? otpController.onOtpSubmit
                                      : null,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

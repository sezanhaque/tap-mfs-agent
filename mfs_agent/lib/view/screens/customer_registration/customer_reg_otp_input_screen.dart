import 'dart:async';

import 'package:agentapp/controller/customer_onboarding_controller.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/app_enums.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:agentapp/view/commonComponents/title_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class CustomerRegOtpInputScreen extends StatefulWidget {
  CustomerRegOtpInputScreen({Key key}) : super(key: key);

  @override
  _CustomerRegOtpInputScreenState createState() =>
      _CustomerRegOtpInputScreenState();
}

class _CustomerRegOtpInputScreenState extends State<CustomerRegOtpInputScreen> {
  Color borderColor = Color(0xFFC2C2C2);
  bool isValid = false;
  Timer _timer;
  int _start = 20;
  bool isTimeOut = true;
  bool isSuccess = false;

  TextEditingController ctrl1 = new TextEditingController();

  void startTimer() {
    const oneSec = const Duration(seconds: 1);
    _timer = new Timer.periodic(
      oneSec,
      (Timer timer) => {
        if (mounted)
          {
            setState(
              () {
                if (_start < 1) {
                  timer.cancel();
                  isTimeOut = false;
                  _start = 0;
                  isValid = false;
                  isSuccess = false;
                } else {
                  _start = _start - 1;
                }
              },
            )
          }
      },
    );
  }

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  @override
  void dispose() {
    super.dispose();
    //ctrl1.dispose();
    _timer.cancel();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<CustomerOnboardingController>(
        builder: (onboardController) {
          return Scaffold(
            resizeToAvoidBottomInset: true,
            appBar: CustomAppBar(
              title: 'customer_registration'.tr,
              actionButtons: [],
            ),
            body: Container(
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
                        Text(
                          'input_otp_message'.tr,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w300,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        PinCodeTextField(
                          obscureText: false,
                          appContext: context,
                          length: 6,
                          // obscureText: signinController.obscurePin.value,
                          animationType: AnimationType.fade,
                          pinTheme: PinTheme(
                            shape: PinCodeFieldShape.box,
                            borderRadius: BorderRadius.circular(10),
                            fieldHeight: SizeConfig.screenHeight * 0.07,
                            fieldWidth:
                                (SizeConfig.screenWidth - (40 + 150)) / 4,
                            activeColor: Colors.grey.withOpacity(.5),
                            selectedColor: PrimaryColor,
                            inactiveColor: Colors.grey.withOpacity(.5),
                            inactiveFillColor: Colors.white,
                            activeFillColor: Colors.white,
                            selectedFillColor: Colors.white,
                          ),
                          animationDuration: Duration(milliseconds: 300),
                          backgroundColor: Colors.white,
                          enableActiveFill: true,

                          keyboardType: TextInputType.number,
                          boxShadows: [ShadowMedium],
                          //errorAnimationController: errorController,
                          controller: ctrl1,
                          onCompleted: (v) {
                            print(onboardController.pin.value);
                          },
                          onChanged: (value) {
                            print(value);
                            setState(() {
                              onboardController.pin.value = value;
                            });
                          },
                          beforeTextPaste: (text) {
                            print("Allowing to paste $text");
                            //if you return true then it will show the paste confirmation dialog. Otherwise if false, then nothing will happen.
                            //but you can show anything you want here, like your pop up saying wrong paste format or etc
                            return false;
                          },
                        ),
                        SizedBox(
                          height: 35,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              _start < 10 ? "00:0${_start}" : "00:${_start}",
                              style: TextStyle(
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            _start > 0
                                ? SizedBox(
                                    height: 14,
                                    width: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          PrimaryColor),
                                    ),
                                  )
                                : SizedBox(),
                          ],
                        ),
                        SizedBox(
                          height: 30,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'didnt_receive_otp'.tr,
                              style: TextStyle(
                                fontSize: 18,
                              ),
                            ),
                            TitleText(
                              text: 'resend_otp'.tr,
                              color: _start > 0
                                  ? PrimaryColor.withOpacity(.5)
                                  : PrimaryColor,
                              fontSize: 18,
                              onPress: _start > 0
                                  ? null
                                  : () {
                                      onboardController
                                          .generateOtp(AppConstants
                                              .getDeviceTypeString())
                                          .then((status) async {
                                        if (status.isSuccess) {
                                          setState(() {
                                            isTimeOut = true;
                                            _timer.cancel();
                                            _start = 20;
                                          });
                                          startTimer();
                                        } else {
                                          showCustomSnackBar(status.message);
                                        }
                                      });
                                    },
                            ),
                          ],
                        ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.only(
                          bottom: SizeConfig.screenHeight * FooterTextPadding),
                      child: !onboardController.isLoading
                          ? FooterButton(
                              title: 'next'.tr,
                              onPress: onboardController.isOtpValid()
                                  ? () {
                                      onboardController
                                          .validateOtp()
                                          .then((status) async {
                                        if (status.isSuccess) {
                                          onboardController.pin.value = "";
                                          goToRoute(onboardController);
                                        } else {
                                          showCustomSnackBar(status.message);
                                        }
                                      });
                                    }
                                  : null,
                            )
                          : Center(child: CircularProgressIndicator()),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void goToRoute(CustomerOnboardingController controller) async {
    // final cameraPermission = Permission.camera;

    // Check if the customer is exists without KYC
    // if (controller.customerFlag == CustomerStatus.ExistingWithoutKyc) {
    //   // Check if the app has camera access permission
    //   if (await cameraPermission.status.isDenied ||
    //       await cameraPermission.status.isPermanentlyDenied) {
    //     getCameraDisclosure(onAccept: () {
    //       Get.toNamed(
    //         RouteHelper.getCustomerRegNidCameraRoute(
    //             AppConstants.REG_IMAGE_TYPE_NID_FRONT),
    //       );
    //     });
    //   } else {
    //     Get.toNamed(
    //       RouteHelper.getCustomerRegNidCameraRoute(
    //           AppConstants.REG_IMAGE_TYPE_NID_FRONT),
    //     );
    //   }
    // }
    // // If the user is a new user
    // else if (controller.customerFlag == CustomerStatus.NewUser) {
    //   if (await cameraPermission.status.isDenied ||
    //       await cameraPermission.status.isPermanentlyDenied) {
    //     getCameraDisclosure(onAccept: () {
    //       Get.toNamed(
    //         RouteHelper.getCustomerRegTermsRoute(),
    //       );
    //     });
    //   } else {
    //     Get.toNamed(
    //       RouteHelper.getCustomerRegTermsRoute(),
    //     );
    //   }
    // }

    switch (controller.customerFlag) {
      case CustomerStatus.ExistingWithoutKyc:
        Get.toNamed(
          RouteHelper.getCustomerRegNidCameraRoute(
              AppConstants.REG_IMAGE_TYPE_NID_FRONT),
        );
        break;
      case CustomerStatus.NewUser:
        Get.toNamed(
          RouteHelper.getCustomerRegTermsRoute(),
        );
        break;
      case CustomerStatus.ExistingWithKyc:
      case CustomerStatus.Default:
      default:
        break;
    }
  }
}

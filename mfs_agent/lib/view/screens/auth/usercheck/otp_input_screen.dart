import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/user_status_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/commonComponents/custom_snackbar.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/commonComponents/title_text.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class OtpInputScreen extends StatefulWidget {
  OtpInputScreen({Key key}) : super(key: key);

  @override
  _OtpInputScreenState createState() => _OtpInputScreenState();
}

class _OtpInputScreenState extends State<OtpInputScreen> {
  Color borderColor = Color(0xFFC2C2C2);
  bool isValid = false;
  Timer _timer;
  int _start = 20;
  bool isTimeOut = true;
  bool isSuccess = false;

  TextEditingController ctrl1 = new TextEditingController();

  void startTimer() {
    const oneSec = const Duration(seconds: 1);
    _timer = Timer.periodic(
      oneSec,
      (_timer) => {
        if (_start < 1)
          {
            _timer.cancel(),
            setState(() {
              isTimeOut = false;
              _start = 0;
              isValid = false;
              isSuccess = false;
            })
          }
        else
          {
            setState(() {
              _start = _start - 1;
            })
          }
        // setState(
        //   () {
        //     if (_start < 1) {
        //       _timer.cancel();
        //       isTimeOut = false;
        //       _start = 20;
        //       isValid = false;
        //       isSuccess = false;
        //     } else {
        //       _start = _start - 1;
        //     }
        //   },
        // )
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
      child: GetBuilder<UserStatusController>(builder: (userStatusController) {
        return Scaffold(
          resizeToAvoidBottomInset: false,
          bottomNavigationBar: BottomWidget(
            children: [
              Padding(
                padding: EdgeInsets.only(
                    bottom: SizeConfig.screenHeight * FooterTextPadding),
                child: !userStatusController.isLoading
                    ? FooterButton(
                        title: 'next_step'.tr,
                        onPress: userStatusController.pin.value != null &&
                                userStatusController.pin.value.length == 6
                            ? () {
                                userStatusController
                                    .validateOtp(
                                        userStatusController
                                            .pin.value, //getOtp(),
                                        userStatusController.otpReferenceId,
                                        userStatusController.mobileNumber.value)
                                    .then((status) async {
                                  if (status.isSuccess) {
                                    Get.toNamed(
                                        RouteHelper.getTermsConditionsRoute());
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
          body: Container(
            child: Padding(
              padding: EdgeInsets.only(
                left: AppLeftPadding,
                right: AppRightPadding,
                top: 20,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomIconButton(
                    icon: Icons.arrow_back,
                  ),
                  SizedBox(
                    height: 20,
                  ),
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
                    appContext: context,
                    length: 6,
                    obscureText: false,
                    //controller.obscurePin.value,
                    animationType: AnimationType.fade,
                    pinTheme: PinTheme(
                      shape: PinCodeFieldShape.box,
                      borderRadius: BorderRadius.circular(8),
                      fieldHeight: SizeConfig.screenHeight * 0.06,
                      fieldWidth: (SizeConfig.screenWidth - (40 + 50)) / 6,
                      activeFillColor: Colors.white,
                      activeColor: Colors.grey.withOpacity(.5),
                      selectedColor: PrimaryColor,
                      inactiveColor: Colors.grey.withOpacity(.5),
                    ),
                    animationDuration: Duration(milliseconds: 300),
                    backgroundColor: Colors.white,
                    enableActiveFill: false,
                    keyboardType: TextInputType.number,
                    //errorAnimationController: errorController,
                    controller: ctrl1,
                    onCompleted: (v) {
                      print(userStatusController.pin.value);
                    },
                    onChanged: (value) {
                      print(value);
                      setState(() {
                        userStatusController.pin.value = value;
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
                      SizedBox(
                        height: 14,
                        width: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(PrimaryColor),
                        ),
                      ),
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
                        color: PrimaryColor,
                        fontSize: 18,
                        onPress: () {
                          userStatusController
                              .generateOtp(AppConstants.getDeviceTypeString(),
                                  userStatusController.mobileNumber.value)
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
            ),
          ),
        );
      }),
    );
  }
}

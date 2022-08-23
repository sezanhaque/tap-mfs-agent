import 'dart:async';

import 'package:agentapp/controller/sign_in_controller.dart';
import 'package:agentapp/controller/user_status_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/card.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:agentapp/view/commonComponents/custom_icon_button.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:agentapp/view/commonComponents/title_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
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
  int start = AppConstants.CHECK_USER_OTP_TIMEOUT;
  bool isTimeOut = false;
  bool isSuccess = false;
  // final telephony = Telephony.instance;
  int remainingSeconds = 0;

  TextEditingController ctrl1 = new TextEditingController();

  // Start timer
  void startTimer() {
    if (_timer != null) _timer.cancel();
    remainingSeconds = start;
    _timer = new Timer.periodic(
      Duration(seconds: 1),
      (_) {
        addTime();
      },
    );
  }

  // Add time to the timer
  void addTime() {
    setState(() {
      if (start > 0) {
        start--;
        remainingSeconds = start;
      } else {
        _timer.cancel();
        isTimeOut = true;
        getErrorDialog();
      }
    });
  }

  // Get the time remaining
  String getRemainingTime() {
    int minutes = (remainingSeconds ~/ 60).toInt();
    int seconds = remainingSeconds % 60;
    String minutesString = minutes.toString().padLeft(2, '0');
    String secondsString = seconds.toString().padLeft(2, '0');
    return minutesString + ':' + secondsString;
  }

  @override
  void initState() {
    super.initState();
    startTimer();
    // initPlatformState();
  }

  @override
  void dispose() {
    super.dispose();
    //ctrl1.dispose();
    _timer.cancel();
  }

  void getErrorDialog() {
    Get.dialog(
        WillPopScope(
          onWillPop: () {
            Get.back();
          },
          child: AppDialog(
            // onClose: () {
            //   Get.back();
            // },
            isDismissible: false,
            padding: EdgeInsets.only(top: 10),
            child: Container(
              child: Container(
                constraints: BoxConstraints(
                  minHeight: 100,
                  minWidth: double.infinity,
                ),
                child: Container(
                    // color: Colors.red,
                    child: Column(
                  children: [
                    Container(
                        // color: Colors.pink,
                        child: SvgPicture.asset(
                      ImageConstants.TRNS_ALERT,
                      height: 125,
                      fit: BoxFit.fitHeight,
                    )),
                    SpaceVerticalMedium(),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        "otp_expired".tr,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SpaceVerticalMedium(),
                    GestureDetector(
                      onTap: () {
                        Get.back();
                        ctrl1.clear();
                        Get.offAllNamed(
                            RouteHelper.getUserMobileNumberInputRoute());
                      },
                      child: CardWrap(
                        cardWidth: double.maxFinite,
                        cardHeight: 51,
                        color: ErrorColor,
                        child: Container(
                          child: Center(
                              child: Text(
                            "try_again".tr,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: Dimensions.FONT_SIZE_LARGE,
                                color: BtnTextColor),
                          )),
                        ),
                      ),
                    )
                  ],
                )),
              ),
            ),
          ),
        ),
        barrierDismissible: false);
  }

  // Future<void> initPlatformState() async {
  //   // Platform messages may fail, so we use a try/catch PlatformException.
  //   // If the widget was removed from the tree while the asynchronous platform
  //   // message was in flight, we want to discard the reply rather than calling
  //   // setState to update our non-existent appearance.
  //
  //   final bool result = await telephony.requestPhoneAndSmsPermissions;
  //
  //   if (result != null && result) {
  //     telephony.listenIncomingSms(
  //         onNewMessage: onMessage, listenInBackground: false);
  //   }
  // }

  // onMessage(SmsMessage message) async {
  //   try {
  //     String formatOtp = filterOptCode(message.body);
  //     ctrl1.text = formatOtp;
  //   } on Exception catch (_) {
  //     print('invalid otp');
  //   }
  // }

  String filterOptCode(String message) {
    String pattern = "(|^)\\d{6}";
    RegExp regExp = new RegExp(pattern);
    if (regExp.hasMatch(message)) {
      return regExp.firstMatch(message)?.group(0);
    }
    return "";
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<UserStatusController>(builder: (userStatusController) {
        return Scaffold(
          resizeToAvoidBottomInset: true,
          // bottomNavigationBar: BottomWidget(
          //   children: [
          //     Padding(
          //       padding: EdgeInsets.only(
          //           bottom: SizeConfig.screenHeight * FooterTextPadding),
          //       child: !userStatusController.isLoading
          //           ? FooterButton(
          //               title: 'next'.tr,
          //               onPress: userStatusController.pin.value != null &&
          //                       userStatusController.pin.value.length == 6
          //                   ? () {
          //                       userStatusController
          //                           .validateOtp()
          //                           .then((status) async {
          //                         if (status.isSuccess) {
          //                           Get.toNamed(
          //                               RouteHelper.getTermsConditionsRoute());
          //                         } else {
          //                           showCustomSnackBar(status.message);
          //                         }
          //                       });
          //                     }
          //                   : null,
          //             )
          //           : Center(child: CircularProgressIndicator()),
          //     ),
          //   ],
          // ),
          body: WillPopScope(
            onWillPop: () {
              Get.offAllNamed(RouteHelper.getPinInputRoute());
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
                              getRemainingTime(),
                              style: TextStyle(
                                fontSize: 16,
                              ),
                            ),
                            SpaceHorizontalSmall(),
                            start > 0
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
                        // Row(
                        //   mainAxisAlignment: MainAxisAlignment.center,
                        //   crossAxisAlignment: CrossAxisAlignment.center,
                        //   children: [
                        //     Text(
                        //       'didnt_receive_otp'.tr,
                        //       style: TextStyle(
                        //         fontSize: 18,
                        //       ),
                        //     ),
                        //     TitleText(
                        //       text: 'resend_otp'.tr,
                        //       color: _start > 0
                        //           ? PrimaryColor.withOpacity(.5)
                        //           : PrimaryColor,
                        //       fontSize: 18,
                        //       onPress: _start > 0
                        //           ? null
                        //           : () {
                        //               userStatusController
                        //                   .generateOtp()
                        //                   .then((status) async {
                        //                 if (status.isSuccess) {
                        //                   setState(() {
                        //                     isTimeOut = true;
                        //                     _timer.cancel();
                        //                     _start = 20;
                        //                   });
                        //                   startTimer();
                        //                 } else {
                        //                   showCustomSnackBar(status.message);
                        //                 }
                        //               });
                        //             },
                        //     ),
                        //   ],
                        // ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.only(
                          bottom: SizeConfig.screenHeight * FooterTextPadding),
                      child: !userStatusController.isLoading
                          ? FooterButton(
                              title: 'next'.tr,
                              onPress: userStatusController.pin.value != null &&
                                      userStatusController.pin.value.length == 6
                                  ? () {
                                      userStatusController
                                          .deviceValidateOtp()
                                          .then((status) async {
                                        if (status.isSuccess) {
                                          // Get.toNamed(RouteHelper
                                          //     .getTermsConditionsRoute());
                                          Get.offAllNamed(
                                              RouteHelper.getDashboardRoute());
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
          ),
        );
      }),
    );
  }
}

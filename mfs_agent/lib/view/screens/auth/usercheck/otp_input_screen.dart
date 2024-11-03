import 'dart:async';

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
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:sms_consent_for_otp_autofill/sms_consent_for_otp_autofill.dart';

class OtpInputScreen extends StatefulWidget {
  @override
  _OtpInputScreenState createState() => _OtpInputScreenState();
}

class _OtpInputScreenState extends State<OtpInputScreen> {
  Color borderColor = Color(0xFFC2C2C2);
  bool isValid = false;
  Timer? _timer;
  int start = AppConstants.CHECK_USER_OTP_TIMEOUT;
  bool isTimeOut = false;
  bool isSuccess = false;
  late SmsConsentForOtpAutofill smsConsentForOtpAutoFill;
  TextEditingController ctrl1 = new TextEditingController();
  int remainingSeconds = 0;

  // Start timer
  void startTimer() {
    if (_timer != null) _timer!.cancel();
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
        _timer!.cancel();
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
    initSmsListeners();
  }

  @override
  void dispose() {
    super.dispose();
    smsConsentForOtpAutoFill.dispose();
    //ctrl1.dispose();
    _timer!.cancel();
  }

  void getErrorDialog() {
    Get.dialog(
        PopScope(
          onPopInvokedWithResult: (didPop, result) => () async {
            if (didPop) {
              Get.back();
              return;
            }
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

  Future<void> initSmsListeners() async {
    smsConsentForOtpAutoFill =
        SmsConsentForOtpAutofill(smsListener: (String code) {
      print("OTP: ${code}");
      onMessage(code);
    });

    registerOtpNumbers();
  }

  void registerOtpNumbers() {
    smsConsentForOtpAutoFill.requestSms(senderPhoneNumber: 'tap');
    smsConsentForOtpAutoFill.requestSms(senderPhoneNumber: 'tap.');

    smsConsentForOtpAutoFill.requestSms(senderPhoneNumber: '16733');

    smsConsentForOtpAutoFill.requestSms(senderPhoneNumber: '01321170263');
    smsConsentForOtpAutoFill.requestSms(senderPhoneNumber: '01321-170263');
    smsConsentForOtpAutoFill.requestSms(senderPhoneNumber: '8801321170263');
    smsConsentForOtpAutoFill.requestSms(senderPhoneNumber: '8801321-170263');
    smsConsentForOtpAutoFill.requestSms(senderPhoneNumber: '+8801321-170263');
    smsConsentForOtpAutoFill.requestSms(senderPhoneNumber: '+880 1321-170263');

    smsConsentForOtpAutoFill.requestSms(senderPhoneNumber: '01552146292');
    smsConsentForOtpAutoFill.requestSms(senderPhoneNumber: '01552-146292');
    smsConsentForOtpAutoFill.requestSms(senderPhoneNumber: '8801552146292');
    smsConsentForOtpAutoFill.requestSms(senderPhoneNumber: '8801552-146292');
    smsConsentForOtpAutoFill.requestSms(senderPhoneNumber: '+8801552-146292');
    smsConsentForOtpAutoFill.requestSms(senderPhoneNumber: '+880 1552-146292');

    smsConsentForOtpAutoFill.requestSms(senderPhoneNumber: '01969935565');
    smsConsentForOtpAutoFill.requestSms(senderPhoneNumber: '01969-935565');
    smsConsentForOtpAutoFill.requestSms(senderPhoneNumber: '8801969935565');
    smsConsentForOtpAutoFill.requestSms(senderPhoneNumber: '8801969-935565');
    smsConsentForOtpAutoFill.requestSms(senderPhoneNumber: '880 1969-935565');
    smsConsentForOtpAutoFill.requestSms(senderPhoneNumber: '+8801969-935565');
    smsConsentForOtpAutoFill.requestSms(senderPhoneNumber: '+880 1969-935565');
  }

  void onMessage(String message) async {
    try {
      // Format the OTP code from the message
      String formatOtp = filterOptCode(message)!;

      // Trigger a UI update to reflect changes in the disabled field
      setState(() {
        // Set the OTP value in the controller, which will display it in the field
        ctrl1.text = formatOtp;

        // Update the user status controller value if needed
        UserStatusController userStatusController =
            Get.find<UserStatusController>();
        userStatusController.otp.value = formatOtp;
      });
    } catch (e) {
      print('Invalid OTP format');
    }
  }

  String? filterOptCode(String message) {
    String pattern = "(|^)\\d{6}";
    RegExp regExp = new RegExp(pattern);
    if (regExp.hasMatch(message)) {
      return regExp.firstMatch(message)?.group(0);
    }
    return "";
  }

  void onOtpSubmit() {
    UserStatusController userStatusController =
        Get.find<UserStatusController>();
    userStatusController.deviceValidateOtp().then((status) async {
      if (status.isSuccess) {
        smsConsentForOtpAutoFill.dispose();
        Get.offAllNamed(RouteHelper.getDashboardRoute());
      } else {
        registerOtpNumbers();
        showCustomSnackBar(status.message);
      }
    });
  }

  bool checkFieldsDisabled() {
    bool disableOtpAutoread = false;
    if (Get.parameters.containsKey('disableOtpAutoread'))
      disableOtpAutoread = Get.parameters['disableOtpAutoread'] == '1';
    return disableOtpAutoread;
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<UserStatusController>(initState: (_) {
        UserStatusController userStatusController =
            Get.find<UserStatusController>();
        userStatusController.otp.value = "";
      }, builder: (userStatusController) {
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
                          enabled: true,
                          readOnly: !checkFieldsDisabled(),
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
                            selectedColor: !checkFieldsDisabled()
                                ? Colors.grey.withOpacity(0.2)
                                : PrimaryColor,
                            inactiveColor: Colors.grey.withOpacity(0.5),
                            disabledColor: Colors.grey.withOpacity(0.2),
                            inactiveFillColor: Colors.white,
                            activeFillColor: Colors.white,
                            selectedFillColor: !checkFieldsDisabled()
                                ? Colors.grey.withOpacity(0.1)
                                : Colors.white,
                          ),
                          animationDuration: Duration(milliseconds: 300),
                          backgroundColor: Colors.white,
                          enableActiveFill: true,
                          enablePinAutofill: true,
                          keyboardType: TextInputType.number,
                          boxShadows: [ShadowMedium],
                          controller: ctrl1,
                          onCompleted: (v) {
                            print("PinCodeTextField value completed: $v");
                            print(userStatusController.otp.value);
                          },
                          onChanged: (value) {
                            print("PinCodeTextField value changed: $value");
                            setState(() {
                              userStatusController.otp.value = value;
                              ctrl1.text = value;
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
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.only(
                          bottom: SizeConfig.screenHeight! * FooterTextPadding),
                      child: userStatusController.isLoading
                          ? Center(child: CircularProgressIndicator())
                          : FooterButton(
                              title: 'next'.tr,
                              onPress:
                                  userStatusController.otp.value.length == 6
                                      ? onOtpSubmit
                                      : null,
                            ),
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

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/registration_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/view/screens/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/screens/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/digit_input.dart';
import 'package:mfs_agent/view/screens/commonComponents/footer_button.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class RegPinInputScreen extends StatefulWidget {
  RegPinInputScreen({Key key}) : super(key: key);

  @override
  _RegPinInputScreenState createState() => _RegPinInputScreenState();
}

class _RegPinInputScreenState extends State<RegPinInputScreen> {
  bool isValid = false;

  bool isSuccess = false;

  TextEditingController ctrl1 = new TextEditingController();
  TextEditingController ctrl2 = new TextEditingController();
  TextEditingController ctrl3 = new TextEditingController();
  TextEditingController ctrl4 = new TextEditingController();
  TextEditingController currCtrl = new TextEditingController();

  FocusNode focusNode1 = new FocusNode();
  FocusNode focusNode2 = new FocusNode();
  FocusNode focusNode3 = new FocusNode();
  FocusNode focusNode4 = new FocusNode();

  void validation(TextEditingController ctrl) async {
    setState(() {
      currCtrl = ctrl;
    });
    String pin = getPin();

    if (pin.length < 4) {
      setState(() {
        this.isValid = false;
        isSuccess = false;
      });
    } else {
      setState(() {
        this.isValid = true;
      });
    }
  }

  String getPin() {
    return ctrl1.text + ctrl2.text + ctrl3.text + ctrl4.text;
  }

  void textSelection(TextEditingController ctrl) {
    ctrl.selection = new TextSelection(
      baseOffset: 0,
      extentOffset: ctrl.text.length,
    );
  }

  @override
  void initState() {
    super.initState();
    currCtrl = ctrl1;
  }

  @override
  void dispose() {
    super.dispose();
    ctrl1.dispose();
    ctrl2.dispose();
    ctrl3.dispose();
    ctrl4.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<RegistrationController>(
        builder: (controller) {
          return Scaffold(
            resizeToAvoidBottomInset: false,
            bottomNavigationBar: BottomWidget(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                      bottom: SizeConfig.screenHeight * FooterTextPadding),
                  child: !controller.isLoading
                      ? FooterButton(
                          title: 'next_step'.tr,
                          onPress: controller.pin.value != null &&
                                  controller.pin.value.length == 4
                              ? () {
                                  /*
                      *todo call the registration API,
                      * if susccess, go to next step,
                      * if failed, get the pin again.try
                    * */
                                  controller
                                      .registerUserFirstStep(
                                    controller.getUserMobileNumber(),
                                    controller.pin.value, //getPin(),
                                    "Bruce",
                                    "Wayne",
                                    "M",
                                    "GENERAL",
                                    "Service",
                                    controller.getUserMno(),
                                  )
                                      .then((status) async {
                                    if (status.isSuccess) {
                                      Get.offAllNamed(
                                        RouteHelper.getRegSuccessScreenRoute(
                                          'agent_creation_success_msg'.tr,
                                          'next_step'.tr,
                                          AppConstants.FROM_REG_FIRST_STEP,
                                          controller.pin.value, //getPin(),
                                        ),
                                      );
                                    } else {
                                      Get.offAllNamed(
                                        RouteHelper.getTechnicalErrorRoute(
                                          'reg_first_step_failed_msg'.tr,
                                          'enter_pin_again'.tr,
                                          'reg_first_step',
                                        ),
                                      );
                                    }
                                  });
                                }
                              : null,
                        )
                      : Center(
                          child: SizedBox(
                          width: 10,
                          height: 10,
                        )),
                ),
              ],
            ),
            body: !controller.isLoading
                ? Container(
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
                            height: 40,
                          ),
                          Center(
                            child: Text(
                              'enter_your_desired_pin'.tr,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w300,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          SizedBox(
                            height: 60,
                          ),
                          PinCodeTextField(
                            appContext: context,
                            length: 4,
                            obscureText: false, //controller.obscurePin.value,
                            animationType: AnimationType.fade,
                            pinTheme: PinTheme(
                              shape: PinCodeFieldShape.box,
                              borderRadius: BorderRadius.circular(5),
                              fieldHeight: SizeConfig.screenHeight * 0.07,
                              fieldWidth:
                                  (SizeConfig.screenWidth - (60 + 100)) / 4,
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
                              print("Completed");
                            },
                            onChanged: (value) {
                              print(value);
                              setState(() {
                                controller.pin.value = value;
                              });
                            },
                            beforeTextPaste: (text) {
                              print("Allowing to paste $text");
                              //if you return true then it will show the paste confirmation dialog. Otherwise if false, then nothing will happen.
                              //but you can show anything you want here, like your pop up saying wrong paste format or etc
                              return false;
                            },
                          ),
                          // Container(
                          //   child: Row(
                          //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          //     crossAxisAlignment: CrossAxisAlignment.start,
                          //     children: [
                          //       SizedBox(
                          //         width: 20,
                          //       ),
                          //       DigitInput(
                          //           ctrl: ctrl1,
                          //           currentCtrl: currCtrl,
                          //           focusNode: focusNode1,
                          //           onChange: (val) {
                          //             validation(ctrl1);
                          //             if (ctrl1.text.length != 0) {
                          //               FocusScope.of(context)
                          //                   .requestFocus(focusNode2);
                          //               textSelection(ctrl2);
                          //             }
                          //           },
                          //           onTap: () => textSelection(ctrl1),
                          //           height: SizeConfig.screenHeight * 0.06,
                          //           width:
                          //               (SizeConfig.screenWidth - (60 + 80)) /
                          //                   4),
                          //       DigitInput(
                          //           ctrl: ctrl2,
                          //           currentCtrl: currCtrl,
                          //           focusNode: focusNode2,
                          //           onChange: (val) {
                          //             validation(ctrl2);
                          //             if (ctrl2.text.length == 0) {
                          //               FocusScope.of(context)
                          //                   .requestFocus(focusNode1);
                          //               textSelection(ctrl1);
                          //             } else {
                          //               FocusScope.of(context)
                          //                   .requestFocus(focusNode3);
                          //               textSelection(ctrl3);
                          //             }
                          //           },
                          //           onTap: () => textSelection(ctrl2),
                          //           height: SizeConfig.screenHeight * 0.06,
                          //           width:
                          //               (SizeConfig.screenWidth - (60 + 80)) /
                          //                   4),
                          //       DigitInput(
                          //           ctrl: ctrl3,
                          //           currentCtrl: currCtrl,
                          //           focusNode: focusNode3,
                          //           onChange: (val) {
                          //             validation(ctrl3);
                          //             if (ctrl3.text.length == 0) {
                          //               FocusScope.of(context)
                          //                   .requestFocus(focusNode2);
                          //               textSelection(ctrl2);
                          //             } else {
                          //               FocusScope.of(context)
                          //                   .requestFocus(focusNode4);
                          //               textSelection(ctrl4);
                          //             }
                          //           },
                          //           onTap: () => textSelection(ctrl3),
                          //           height: SizeConfig.screenHeight * 0.06,
                          //           width:
                          //               (SizeConfig.screenWidth - (60 + 80)) /
                          //                   4),
                          //       DigitInput(
                          //           ctrl: ctrl4,
                          //           currentCtrl: currCtrl,
                          //           focusNode: focusNode4,
                          //           onChange: (val) {
                          //             validation(ctrl4);
                          //             if (ctrl4.text.length == 0) {
                          //               FocusScope.of(context)
                          //                   .requestFocus(focusNode3);
                          //               textSelection(ctrl3);
                          //             } else {
                          //               FocusScope.of(context).unfocus();
                          //             }
                          //           },
                          //           onTap: () => textSelection(ctrl4),
                          //           height: SizeConfig.screenHeight * 0.06,
                          //           width:
                          //               (SizeConfig.screenWidth - (60 + 80)) /
                          //                   4),
                          //       SizedBox(
                          //         width: 20,
                          //       ),
                          //     ],
                          //   ),
                          // ),
                        ],
                      ),
                    ),
                  )
                : Center(
                    child: CircularPercentIndicator(
                    //circular progress indicator
                    radius: 300.0,
                    //radius for circle
                    lineWidth: 10.0,
                    //width of circle line
                    animation: true,
                    //animate when it shows progress indicator first
                    //percent: 60 / 100,
                    //vercentage value: 0.6 for 60% (60/100 = 0.6)
                    center: Text(
                      "agent_account_being_created".tr,
                      style: TextStyle(fontSize: 18.0),
                      textAlign: TextAlign.center,
                    ),
                    //center text, you can set Icon as well
                    backgroundColor: Colors.grey.withOpacity(.3),
                    //backround of progress bar
                    circularStrokeCap: CircularStrokeCap.round,
                    //corner shape of progress bar at start/end
                    progressColor: PrimaryColor, //progress bar color
                  )),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/registration_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';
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

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    //ctrl1.dispose();
    super.dispose();
    //ctrl1.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<RegistrationController>(
        builder: (controller) {
          return Scaffold(
            resizeToAvoidBottomInset: true,
            // bottomNavigationBar: BottomWidget(
            //   children: [
            //     Padding(
            //       padding: EdgeInsets.only(
            //           bottom: SizeConfig.screenHeight * FooterTextPadding),
            //       child: !controller.isLoading
            //           ? FooterButton(
            //               title: 'next'.tr,
            //               onPress: controller.isPinValid()
            //                   ? () {
            //                       Get.offAllNamed(RouteHelper
            //                           .getRegSecondStepStartScreen());
            //                     }
            //                   : null,
            //             )
            //           : Center(
            //               child: SizedBox(
            //               width: 10,
            //               height: 10,
            //             )),
            //     ),
            //   ],
            // ),
            body: !controller.isLoading
                ? Container(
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
                                  // SystemChannels.platform
                                  //     .invokeMethod('SystemNavigator.pop');
                                  Navigator.pop(context);
                                },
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
                              Row(
                                children: [
                                  Expanded(
                                    child: PinCodeTextField(
                                      obscureText: false,
                                      appContext: context,
                                      length: 4,
                                      // obscureText: signinController.obscurePin.value,
                                      animationType: AnimationType.fade,
                                      pinTheme: PinTheme(
                                        shape: PinCodeFieldShape.box,
                                        borderRadius: BorderRadius.circular(5),
                                        fieldHeight:
                                            SizeConfig.screenHeight * 0.07,
                                        fieldWidth: (SizeConfig.screenWidth -
                                                (40 + 120)) /
                                            4,
                                        activeColor:
                                            Colors.grey.withOpacity(.5),
                                        selectedColor: PrimaryColor,
                                        inactiveColor:
                                            Colors.grey.withOpacity(.5),
                                        inactiveFillColor: Colors.white,
                                        activeFillColor: Colors.white,
                                        selectedFillColor: Colors.white,
                                      ),
                                      animationDuration:
                                          Duration(milliseconds: 300),
                                      backgroundColor: Colors.white,
                                      enableActiveFill: true,

                                      keyboardType: TextInputType.number,
                                      boxShadows: [ShadowMedium],
                                      //errorAnimationController: errorController,
                                      controller:
                                          TextEditingController(), //ctrl1,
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
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Padding(
                              padding: EdgeInsets.only(
                                  bottom: SizeConfig.screenHeight *
                                      FooterTextPadding),
                              child: FooterButton(
                                title: 'next'.tr,
                                onPress: controller.isPinValid()
                                    ? () {
                                        Get.offAllNamed(RouteHelper
                                            .getRegSecondStepStartScreen());
                                      }
                                    : null,
                              )),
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
                    ),
                  ),
          );
        },
      ),
    );
  }
}

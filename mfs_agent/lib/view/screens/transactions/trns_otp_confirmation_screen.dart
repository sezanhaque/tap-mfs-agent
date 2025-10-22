import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/clonedWidgets/slide_to_confirm.dart';
import 'package:agentapp/view/commonComponents/countdownTimer.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../helper/app_utlis.dart';

class TrnsOtpConfirmationScreen extends StatefulWidget {
  TrnsOtpConfirmationScreen({Key? key, this.onComplete}) : super(key: key);
  final onComplete;

  @override
  _TrnsOtpConfirmationScreenState createState() =>
      _TrnsOtpConfirmationScreenState();
}

class _TrnsOtpConfirmationScreenState extends State<TrnsOtpConfirmationScreen> {
  TextEditingController pinCodeController = new TextEditingController(text: "");
  late var controller;
  void resetThisPage() {
    pinCodeController.clear();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }
  // void getProcessingDialog() {
  //   Get.dialog(
  //       WillPopScope(
  //         onWillPop: () {},
  //         child: AppDialog(
  //           isDismissible: false,
  //           child: Center(
  //             child: (Column(
  //               children: [
  //                 Container(
  //                   height: 83,
  //                   width: 83,
  //                   decoration: BoxDecoration(
  //                       color: Colors.white,
  //                       // shape: BoxShape.circle,
  //                       borderRadius: BorderRadius.all(Radius.circular(100)),
  //                       border: Border.all(width: 4, color: PrimaryColor)),
  //                   child: Center(child: CircularProgressIndicator()),
  //                 ),
  //                 SpaceVerticalMedium(),
  //                 Text("processing!"),
  //                 SpaceVerticalMedium(),
  //               ],
  //             )),
  //           ),
  //         ),
  //       ),
  //       barrierDismissible: false);
  // }
  //
  // void getErrorDialog(TrnsController controller, String errorText) {
  //   Get.dialog(
  //       WillPopScope(
  //         onWillPop: () {
  //           Get.back();
  //           resetThisPage(controller);
  //           controller.update();
  //         },
  //         child: AppDialog(
  //           // onClose: () {
  //           //   Get.back();
  //           //   resetThisPage(controller);
  //           //   controller.update();
  //           // },
  //           isDismissible: false,
  //           padding: EdgeInsets.only(top: 10),
  //           child: Container(
  //             child: Container(
  //               constraints: BoxConstraints(
  //                 minHeight: 100,
  //                 minWidth: double.infinity,
  //               ),
  //               child: Container(
  //                   // color: Colors.red,
  //                   child: Column(
  //                 children: [
  //                   Container(
  //                       // color: Colors.pink,
  //                       child: SvgPicture.asset(
  //                     ImageConstants.TRNS_ALERT,
  //                     height: 125,
  //                     fit: BoxFit.fitHeight,
  //                   )),
  //                   SpaceVerticalMedium(),
  //                   Padding(
  //                     padding: const EdgeInsets.symmetric(horizontal: 16),
  //                     child: Text(
  //                       errorText,
  //                       textAlign: TextAlign.center,
  //                     ),
  //                   ),
  //                   SpaceVerticalMedium(),
  //                   GestureDetector(
  //                     onTap: () {
  //                       Get.back();
  //                       resetThisPage(controller);
  //                       controller.update();
  //                     },
  //                     child: CardWrap(
  //                       cardWidth: double.maxFinite,
  //                       cardHeight: 51,
  //                       color: ErrorColor,
  //                       child: Container(
  //                         child: Center(
  //                             child: Text(
  //                           "আবার চেষ্টা করুন",
  //                           textAlign: TextAlign.center,
  //                           style: TextStyle(
  //                               fontSize: Dimensions.FONT_SIZE_LARGE,
  //                               color: BtnTextColor),
  //                         )),
  //                       ),
  //                     ),
  //                   )
  //                 ],
  //               )),
  //             ),
  //           ),
  //         ),
  //       ),
  //       barrierDismissible: false);
  // }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder(
        initState: (_) {
          resetThisPage();
        },
        builder: (dynamic _) {
          return Scaffold(
            bottomNavigationBar: Padding(
              padding: const EdgeInsets.only(
                left: AppLeftPadding,
                right: AppRightPadding,
                bottom: FooterButtonPadding,
              ),
              child: LayoutBuilder(
                builder: (BuildContext lcontext, BoxConstraints lconstraints) =>
                    Container(
                      width: lconstraints.maxWidth,
                      decoration: BoxDecoration(
                        // shape: BoxShape.circle,
                        borderRadius: BorderRadius.all(Radius.circular(100)),
                      ),
                      child: ConfirmationSlider(
                        disabled: !controller.pinValid,
                        text: 'slide_to_pay'.tr,
                        backgroundColorEnd: Colors.green,
                        onConfirmation: () {
                          controller.transactionSubmit(
                            this,
                            int.parse(Get.parameters['trnsType']!),
                          );
                        },
                      ),
                    ),
              ),
            ),
            appBar: CustomAppBar(
              title: getTrnsAppBarTitle(
                transactionType: int.parse(Get.parameters['trnsType']!),
                overWriteTitle: controller.selectedCompany != null
                    ? controller.selectedCompany.description
                    : '',
              ),
            ),
            body: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.only(
                  left: AppLeftPadding,
                  right: AppRightPadding,
                  top: 30,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text(
                        "trns_confirm_otp_text".tr,
                        style: TextStyle(
                          fontSize: Dimensions.FONT_SIZE_DEFAULT,
                        ),
                      ),
                    ),
                    SpaceVerticalMedium(),
                    PinCodeTextField(
                      controller: pinCodeController,
                      obscureText: true,
                      appContext: context,
                      length: 6,
                      // obscureText: signinController.obscurePin.value,
                      animationType: AnimationType.fade,
                      pinTheme: PinTheme(
                        shape: PinCodeFieldShape.box,
                        borderRadius: BorderRadius.circular(5),
                        fieldHeight: SizeConfig.screenHeight! * 0.07,
                        fieldWidth: (SizeConfig.screenWidth! - (40 + 120)) / 4,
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
                      // controller: ctrl1,
                      onCompleted: (v) {
                        print("Completed");
                        controller.pinValid = true;
                        controller.update();
                      },
                      onChanged: (value) {
                        // if (value.length == 4) {
                        //   controller.pinValid = true;
                        // }
                        print(value);
                        controller.pinValid = false;
                      },
                      beforeTextPaste: (text) {
                        print("Allowing to paste $text");
                        //if you return true then it will show the paste confirmation dialog. Otherwise if false, then nothing will happen.
                        //but you can show anything you want here, like your pop up saying wrong paste format or etc
                        return false;
                      },
                    ),
                    SpaceVerticalMedium(),
                    CountdownTimer(
                      startFrom: 12,
                      onComplete: () async {
                        print('tpp');
                      },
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
}

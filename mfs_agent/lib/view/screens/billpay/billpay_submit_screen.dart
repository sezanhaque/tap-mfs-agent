import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/billpay_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/dimensions.dart';
import 'package:mfs_agent/view/commonComponents/card.dart';
import 'package:mfs_agent/view/commonComponents/custom_app_bar.dart';
import 'package:mfs_agent/view/commonComponents/info_cell.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:slider_button/slider_button.dart';

class BillPaySubmitScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(child: GetBuilder<BillPayController>(builder: (controller) {
      return Scaffold(
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.only(
              left: AppLeftPadding,
              right: AppRightPadding,
              bottom: AppBottomPadding),
          child: LayoutBuilder(
            builder: (BuildContext lcontext, BoxConstraints lconstraints) =>
                Container(
              width: lconstraints.maxWidth,
              decoration: BoxDecoration(
                  // shape: BoxShape.circle,
                  borderRadius: BorderRadius.all(Radius.circular(100)),
                  border: Border.all(width: 1, color: SubTextColor)),
              child: !controller.pinValid
                  ? SizedBox.shrink()
                  : SliderButton(
                      dismissible: false,
                      backgroundColor: Colors.white,
                      shimmer: false,
                      alignLabel: Alignment.center,
                      width: lconstraints.maxWidth,
                      boxShadow:
                          BoxShadow(color: SubTextColor, spreadRadius: 1),
                      action: () {
                        controller.nidFeesPayment(); // getSuccessDialog();
                        // getErrorDialog();

                        ///Do something here
                        // Navigator.of(context).pop();
                        // Get.back();
                      },
                      label: Text(
                        "স্লাইড টু পে",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: PrimaryColor,
                            fontSize: Dimensions.FONT_SIZE_LARGE),
                      ),
                      // icon: Container(
                      //   color: Colors.pink,
                      //   child: Icon(
                      //     Icons.chevron_right,
                      //     size: 36,
                      //     color: PrimaryColor,
                      //   ),
                      // ),
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Container(
                          height: 52,
                          width: 52,
                          decoration: BoxDecoration(
                              color: PrimaryColor,
                              // shape: BoxShape.circle,
                              borderRadius:
                                  BorderRadius.all(Radius.circular(100)),
                              border:
                                  Border.all(width: 1, color: SubTextColor)),
                          child: Icon(
                            Icons.chevron_right,
                            size: 36,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ),
        appBar: CustomAppBar(title: "NID Fees"),
        body: controller.isLoading
            ? Container(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            : controller.ErrorMessage != ""
                ? Container(
                    child: Center(
                        child: Text(
                    controller.ErrorMessage,
                    style: TextStyle(color: ErrorColor),
                  )))
                : SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.only(
                          left: AppLeftPadding,
                          right: AppRightPadding,
                          top: 30),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Text(
                              "লেনদেনের বিবরণী",
                              style: TextStyle(
                                  fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE),
                            ),
                          ),
                          SpaceVerticalMedium(),
                          CardWrap(
                            cardWidth: double.maxFinite,
                            color: COLOR_INPUT_TEXT_BACKGROUND,
                            child: Padding(
                              padding: const EdgeInsets.all(15.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "NID Fees:",
                                    style: TextStyle(
                                        fontSize: Dimensions.FONT_SIZE_SMALL,
                                        color: PrimaryColor),
                                  ),
                                  Text(
                                    "NID Number: ${controller.nidNumberTextController.text}",
                                    style: TextStyle(
                                        fontSize: Dimensions.FONT_SIZE_SMALL),
                                  ),
                                  Text(
                                    "Correction Type: ${controller.selectedCorrectionType.description}",
                                    style: TextStyle(
                                        fontSize: Dimensions.FONT_SIZE_SMALL),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SpaceVerticalMedium(),
                          Row(
                            children: [
                              InfoCell(
                                  title: "অ্যামাউণ্ট",
                                  text:
                                      "৳ ${controller.ammountTextController.text}"),
                              SpaceHorizontalMedium(),
                              InfoCell(
                                  title: "কমিশন",
                                  text: controller.chargeAmount.toString()),
                            ],
                          ),
                          Row(
                            children: [
                              InfoCell(
                                  title: "টোটাল অ্যামাউণ্ট",
                                  text:
                                      "৳ ${double.parse(controller.ammountTextController.text) + controller.chargeAmount}"),
                              SpaceHorizontalMedium(),
                              InfoCell(
                                  title: "বর্তমান ব্যালেন্স",
                                  text: controller.walletBanance.toString()),
                            ],
                          ),
                          SpaceVerticalMedium(),
                          Center(
                            child: Text(
                              "সঠিকভাবে আপনার পিন নাম্বার লিখুন",
                            ),
                          ),
                          SpaceVerticalMedium(),
                          PinCodeTextField(
                            appContext: context,
                            length: 4,
                            // obscureText: signinController.obscurePin.value,
                            animationType: AnimationType.fade,
                            pinTheme: PinTheme(
                              shape: PinCodeFieldShape.box,
                              borderRadius: BorderRadius.circular(5),
                              fieldHeight: SizeConfig.screenHeight * 0.07,
                              fieldWidth:
                                  (SizeConfig.screenWidth - (40 + 120)) / 4,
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
                            },
                            onChanged: (value) {
                              print(value);
                              controller.pinValid = false;
                              controller.userPinInput = value;
                            },
                            beforeTextPaste: (text) {
                              print("Allowing to paste $text");
                              //if you return true then it will show the paste confirmation dialog. Otherwise if false, then nothing will happen.
                              //but you can show anything you want here, like your pop up saying wrong paste format or etc
                              return false;
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
      );
    }));
  }
}

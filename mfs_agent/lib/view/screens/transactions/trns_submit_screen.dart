import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/billpay_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/dimensions.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/card.dart';
import 'package:mfs_agent/view/commonComponents/custom_app_bar.dart';
import 'package:mfs_agent/view/commonComponents/custom_dialog.dart';
import 'package:mfs_agent/view/commonComponents/info_cell.dart';
import 'package:mfs_agent/view/screens/transactions/trns_helper.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:slider_button/slider_button.dart';

class TrnsSubmitScreen extends StatelessWidget {
  Widget getTransactionSummary(controller) {
    if ((int.parse(Get.parameters['trnsType']) == TrnsType.NIDFees.index)) {
      return getNidTransactionSummary(controller);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.CashIn.index)) {
      return getCashInTransactionSummary(controller);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.Institution.index)) {
      return getInstitutionTransactionSummary(controller);
    }
  }

  List<Widget> getTransactionAmountInfoCells({controller, payload = null}) {
    if ((int.parse(Get.parameters['trnsType']) == TrnsType.NIDFees.index)) {
      return getNidTransactionAmountInfoCells(controller);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.CashIn.index)) {
      return getCashInTransactionAmountInfoCells(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.Institution.index)) {
      return [SizedBox.shrink()];
    } else
      return [SizedBox.shrink()];
  }

  List<Widget> getNidTransactionAmountInfoCells(TrnsController controller) {
    return [SizedBox.shrink()];
    // return [
    //   Row(
    //     children: [
    //       InfoCell(
    //           title: "অ্যামাউণ্ট",
    //           text: "৳ ${controller.amountTextController.text}"),
    //       SpaceHorizontalMedium(),
    //       InfoCell(title: "কমিশন", text: controller.chargeAmount.toString()),
    //     ],
    //   ),
    //   Row(
    //     children: [
    //       InfoCell(
    //           title: "টোটাল অ্যামাউণ্ট",
    //           text:
    //               "৳ ${double.parse(controller.amountTextController.text) + controller.chargeAmount}"),
    //       SpaceHorizontalMedium(),
    //       InfoCell(
    //           title: "বর্তমান ব্যালেন্স",
    //           text: controller.walletBanance.toString()),
    //     ],
    //   ),
    // ];
  }

  List<Widget> getCashInTransactionAmountInfoCells(
      TrnsController controller, payload) {
    double charge =
        (payload != null ? payload['charge'] : controller.chargeAmount);
    double balance = payload != null
        ? controller.walletBanance
        : (controller.walletBanance -
            double.parse(controller.amountTextController.text) +
            charge);
    return [
      payload != null
          ? Row(
              children: [
                InfoCell(
                    title: "ট্রানজেকশন নাম্বার", text: "${payload['trxId']}"),
                SpaceHorizontalMedium(),
                InfoCell(
                    title: "সময়",
                    text: DateTime.now().hour.toString() +
                        ':' +
                        DateTime.now().minute.toString()),
              ],
            )
          : SizedBox.shrink(),
      Row(
        children: [
          InfoCell(
              title: "অ্যামাউণ্ট",
              text: "৳ ${controller.amountTextController.text}"),
          SpaceHorizontalMedium(),
          InfoCell(title: "কমিশন", text: "৳ " + (charge).toString()),
        ],
      ),
      Row(
        children: [
          InfoCell(
              title: "টোটাল অ্যামাউণ্ট",
              text:
                  "৳ ${double.parse(controller.amountTextController.text) - charge}"),
          SpaceHorizontalMedium(),
          InfoCell(
              title: "নতুন ব্যালেন্স",
              text: "৳ " + (balance).toStringAsFixed(2)),
        ],
      ),
    ];
  }

  Widget getNidTransactionSummary(TrnsController controller) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "To:",
            style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_SMALL, color: PrimaryColor),
          ),
          Text(
            "NID Number: ${controller.recipientPhoneNumberController.text}",
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
          ),
          Text(
            "Correction Type: ${controller.selectedCorrectionType.description}",
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
          ),
        ],
      );
  Widget getCashInTransactionSummary(TrnsController controller) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "To: " + controller.recipientPhoneNumberController.text,
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
          ),
        ],
      );

  Widget getInstitutionTransactionSummary(TrnsController controller) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            getTrnsAppBarTitle(int.parse(Get.parameters['trnsType'])),
            style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_SMALL, color: PrimaryColor),
          ),
          Text(
            "Student ID: " + controller.recipientPhoneNumberController.text,
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
          ),
          Text(
            "Short Name: " + controller.recipientShortName.text,
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
          ),
        ],
      );

  void getProcessingDialog() {
    Get.dialog(WillPopScope(
      onWillPop: () {},
      child: AppDialog(
        child: Center(
          child: (Column(
            children: [
              Container(
                height: 83,
                width: 83,
                decoration: BoxDecoration(
                    color: Colors.white,
                    // shape: BoxShape.circle,
                    borderRadius: BorderRadius.all(Radius.circular(100)),
                    border: Border.all(width: 4, color: PrimaryColor)),
                child: Center(child: CircularProgressIndicator()),
              ),
              SpaceVerticalMedium(),
              Text("processing!"),
              SpaceVerticalMedium(),
            ],
          )),
        ),
      ),
    ));
  }

  void getSuccessDialog(TrnsController controller, payload) {
    String descText = '';
    if (Get.parameters['trnsType'] == TrnsType.CashIn.index.toString())
      descText =
          '৳ ${controller.amountTextController.text} টাকা ট্রান্সফার সফলভাবে সম্পন্ন হয়েছে';
    else
      descText =
          "৳ ${controller.amountTextController.text} টাকার NID Service সংক্রান্ত বিল সফলভাবে গৃহীত হয়েছে";

    Get.dialog(WillPopScope(
      onWillPop: () => controller.backToHome(),
      child: AppDialog(
        onClose: () => controller.backToHome(),
        child: Container(
          child: LayoutBuilder(
            builder: (BuildContext lcontext, BoxConstraints lconstraints) =>
                Container(
              height: lcontext.height - 117,
              child: (Column(
                children: [
                  Container(
                    height: 83,
                    width: 83,
                    decoration: BoxDecoration(
                        color: Colors.white,
                        // shape: BoxShape.circle,
                        borderRadius: BorderRadius.all(Radius.circular(100)),
                        border: Border.all(width: 4, color: PrimaryColor)),
                    child: Icon(
                      Icons.done,
                      color: PrimaryColor,
                      size: 48,
                    ),
                  ),
                  SpaceVerticalMedium(),
                  Text("অভিনন্দন!"),
                  SpaceVerticalMedium(),
                  Text(
                    descText,
                    textAlign: TextAlign.center,
                  ),
                  SpaceVerticalMedium(),
                  CardWrap(
                    cardWidth: double.maxFinite,
                    color: COLOR_INPUT_TEXT_BACKGROUND,
                    child: Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: getTransactionSummary(controller),
                    ),
                  ),
                  SpaceVerticalMedium(),
                  ...getTransactionAmountInfoCells(
                      controller: controller, payload: payload),
                  Expanded(
                    child: Container(
                      child: GestureDetector(
                        onTap: () => controller.backToHome(),
                        child: Column(
                          children: [
                            Expanded(
                              child: Container(
                                alignment: Alignment.bottomCenter,
                                child: Icon(
                                  Icons.home,
                                  color: PrimaryColor,
                                  size: 36,
                                ),
                              ),
                            ),
                            Text(
                              "হোম",
                              style: TextStyle(
                                fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                                color: PrimaryColor,
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              )),
            ),
          ),
        ),
      ),
    ));
  }

  void getErrorDialog(TrnsController controller, String errorText) {
    Get.dialog(WillPopScope(
      onWillPop: () => controller.backToHome(),
      child: AppDialog(
        onClose: () => controller.backToHome(),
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
                    errorText,
                    textAlign: TextAlign.center,
                  ),
                ),
                SpaceVerticalMedium(),
                GestureDetector(
                  onTap: () {
                    Get.back();
                    controller.transactionSubmit(
                        this, int.parse(Get.parameters['trnsType']));
                  },
                  child: CardWrap(
                    cardWidth: double.maxFinite,
                    cardHeight: 51,
                    color: ErrorColor,
                    child: Container(
                      child: Center(
                          child: Text(
                        "আবার চেষ্টা করুন",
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
    ));
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(child: GetBuilder<TrnsController>(builder: (controller) {
      return Scaffold(
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.only(
              left: AppLeftPadding,
              right: AppRightPadding,
              bottom: FooterButtonPadding),
          child: !controller.pinValid
              ? SizedBox.shrink()
              : LayoutBuilder(
                  builder:
                      (BuildContext lcontext, BoxConstraints lconstraints) =>
                          Container(
                    width: lconstraints.maxWidth,
                    decoration: BoxDecoration(
                        // shape: BoxShape.circle,
                        borderRadius: BorderRadius.all(Radius.circular(100)),
                        border: Border.all(width: 1, color: SubTextColor)),
                    child: SliderButton(
                      dismissible: false,
                      backgroundColor: Colors.white,
                      shimmer: false,
                      alignLabel: Alignment.center,
                      width: lconstraints.maxWidth,
                      boxShadow:
                          BoxShadow(color: SubTextColor, spreadRadius: 1),
                      action: () {
                        controller.transactionSubmit(
                            this,
                            int.parse(Get.parameters[
                                'trnsType'])); // getSuccessDialog();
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
        appBar: CustomAppBar(
            title: getTrnsAppBarTitle(int.parse(Get.parameters['trnsType']))),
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
                            boxConstraints: new BoxConstraints(
                              minHeight: 63.0,
                            ),
                            cardWidth: double.maxFinite,
                            color: COLOR_INPUT_TEXT_BACKGROUND,
                            child: Padding(
                              padding: const EdgeInsets.all(15.0),
                              child: getTransactionSummary(controller),
                            ),
                          ),
                          SpaceVerticalMedium(),
                          ...getTransactionAmountInfoCells(
                              controller: controller),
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
                              controller.userPinInput = v;
                              controller.pinValid = true;
                              controller.update();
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

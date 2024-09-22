import 'package:agentapp/controller/trns_controller.dart';
import 'package:agentapp/data/model/response/reb_prepaid_receipt_model.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/card.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/commonComponents/header_underlined.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class REBPrepaidScreen extends StatelessWidget {
  Widget TypeCell(imagePath, text) {
    return Container(
      height: 50,
      padding: EdgeInsets.symmetric(horizontal: 13),
      decoration: BoxDecoration(
          color: Green100,
          border: Border.all(width: 1, color: Green500),
          borderRadius: BorderRadiusMedium),
      child: Row(
        children: [
          SvgPicture.asset(
            imagePath,
            fit: BoxFit.contain,
            // height: 30,
            // width: 30,
          ),
          SpaceHorizontalSmall(),
          Text(text),
        ],
      ),
    );
  }

  Widget PendingBills({TrnsController? controller, required element}) {
    return Column(
      children: [
        Container(
          width: (SizeConfig.screenWidth! - 40),
          padding: EdgeInsets.only(left: 18, right: 18, top: 12, bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(width: 1, color: Color(0xFFC2C2C2)),
            borderRadius: BorderRadiusMedium,
            boxShadow: [ShadowMedium],
          ),
          child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                /// Details
                Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${'meter_number'.tr}: ${element.meterNumber}",
                      style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
                    ),
                    SpaceVerticalSmall(),
                    Text(
                      "${'transaction_id'.tr}:",
                      style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                    ),
                    Text(
                      "${element.grossAmount}",
                      style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                    ),
                    Text(
                      "${'date'.tr}: ${element.transactionDate}",
                      style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                    ),
                  ],
                ),

                /// Button
                Container(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        child: Text(
                          'try_again'.tr.toUpperCase(),
                          style:
                              TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                        ),
                        onPressed: () {
                          controller!
                              .REBPrepaidRetry(this, element.grossAmount);
                        },
                        style: ButtonStyle(
                          backgroundColor: WidgetStateColor.resolveWith(
                              (states) => PrimaryColor),
                          shape:
                              WidgetStateProperty.all<RoundedRectangleBorder>(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadiusSmall,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ]),
        ),
        SpaceVerticalMedium(),
      ],
    );
  }

  void getProcessingDialog({String message = "processing"}) {
    Get.dialog(
        PopScope(
          onPopInvokedWithResult: (didPop, result) => () async {
            if (didPop) {
              return;
            }
          },
          child: AppDialog(
            isDismissible: false,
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
                  Text("${'$message'.tr}"),
                  SpaceVerticalMedium(),
                ],
              )),
            ),
          ),
        ),
        barrierDismissible: false);
  }

  void getSuccessDialog(TrnsController controller, payload) {
    showMessageDialog(
        onClose: () => controller.backToHome(),
        isDismissible: false,
        isError: false,
        isTrnsactionSuccess: true,
        bodyContent: Column(
          children: [
            Text(
              "congratulations".tr,
              style: TextStyle(
                  color: PrimaryColor,
                  fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE + 2),
            ),
            SpaceVerticalMedium(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: TextStyle(color: Colors.black),
                    children: <TextSpan>[
                      TextSpan(text: "${'bill_paid_successfully'.tr}"),
                    ],
                  ),
                ),
                SpaceHorizontalSmall(),
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: payload));
                    showSnackBar(
                        message: 'transaction_number_copied'.tr,
                        type: SnackbarType.Information.index);
                  },
                  child: SvgPicture.asset(ImageConstants.COPY),
                ),
              ],
            ),
            SpaceVerticalMedium(),
            GestureDetector(
              onTap: () {
                Clipboard.setData(ClipboardData(text: payload));
                showSnackBar(
                    message: 'transaction_number_copied'.tr,
                    type: SnackbarType.Information.index);
              },
              child: CardWrap(
                cardWidth: double.maxFinite,
                color: COLOR_INPUT_TEXT_BACKGROUND,
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Text(payload),
                ),
              ),
            ),
          ],
        ),
        footerContent: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              ImageConstants.home_solid,
              width: 30,
              color: PrimaryColor,
            ),
            Text(
              'home'.tr,
              style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_LARGE, color: PrimaryColor),
            ),
            SpaceVerticalSmall()
          ],
        ),
        // footerBgColor: PrimaryColor,
        footerWidgetOnTap: () => controller.backToHome());
  }

  void getErrorDialog(TrnsController controller, String errorText) {
    Get.dialog(
        PopScope(
          onPopInvokedWithResult: (didPop, result) => () async {
            if (didPop) {
              Get.back();
              controller.update();
              return;
            }
          },
          child: AppDialog(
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
                        errorText,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SpaceVerticalMedium(),
                    GestureDetector(
                      onTap: () {
                        Get.back();
                        // resetThisPage(controller);
                        // controller.update();
                      },
                      child: CardWrap(
                        cardWidth: double.maxFinite,
                        cardHeight: 51,
                        color: ErrorColor,
                        child: Container(
                          child: Center(
                              child: Text(
                            "please_try_again".tr,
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

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return SafeArea(
      child: GetBuilder<TrnsController>(
        initState: (_) async {
          TrnsController controller = Get.find<TrnsController>();
          controller.resetValues();
          controller.rebPrepaidServiceList = [];
          controller.isLoading = true;
          await controller.getREBPrepaidPendingList();
          // controller.isLoading = false;
        },
        builder: (controller) {
          return Scaffold(
            appBar: CustomAppBar(
              title: 'REBPrepaid'.tr,
            ),
            body: Container(
              child: controller.isLoading
                  ? Container(child: Center(child: CircularProgressIndicator()))
                  : SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.only(
                            left: AppLeftPadding,
                            right: AppRightPadding,
                            top: 20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'select_your_option'.tr,
                              style: TextStyle(
                                  fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE),
                            ),
                            SpaceVerticalMedium(),
                            InkWell(
                              child: TypeCell(
                                  ImageConstants.NEW_BILL, 'new_bill'.tr),
                              onTap: () {
                                // Get.toNamed(RouteHelper.getTrnsAmountInputScreen(
                                //     int.parse(Get.parameters['trnsType'])));
                                Get.toNamed(RouteHelper.getTrnsInfoInputScreen(
                                    TrnsType.REBPrepaid.index));
                                // controller.REBPrepaidRetry(
                                //     this, "REBPRMTPE5TRJVOYA");
                              },
                            ),
                            SpaceVerticalMedium(),
                            HeaderUnderlined(
                                title: "pending_bills".tr,
                                textColor: COLOR_INPUT_TEXT),
                            SpaceVerticalMedium(),
                            controller.rebPrepaidServiceList.length == 0
                                ? Text(
                                    'no_recent_pending_bills'.tr,
                                    style: TextStyle(
                                        fontSize: Dimensions.FONT_SIZE_DEFAULT),
                                  )
                                : ListView.builder(
                                    shrinkWrap: true,
                                    physics: NeverScrollableScrollPhysics(),
                                    itemCount:
                                        controller.rebPrepaidServiceList.length,
                                    itemBuilder:
                                        (BuildContext context, int index) {
                                      return PendingBills(
                                          controller: controller,
                                          element: controller
                                              .rebPrepaidServiceList[index]);
                                    }),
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

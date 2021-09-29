import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/trns_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/dimensions.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/card.dart';
import 'package:mfs_agent/view/commonComponents/custom_app_bar.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';

class TrnsInfoConfirmScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(child: GetBuilder<TrnsController>(builder: (controller) {
      return Scaffold(
        bottomNavigationBar: BottomWidget(
          children: [
            Padding(
              padding: EdgeInsets.only(
                  bottom: SizeConfig.screenHeight * FooterTextPadding),
              child: FooterButton(
                title: 'next'.tr,
                onPress: () {
                  Get.toNamed(RouteHelper.getTrnsSubmitScreen(
                      int.parse(Get.parameters['trnsType'])));
                },
              ),
            ),
          ],
        ),
        appBar: CustomAppBar(title: "nid_fees".tr),
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(
                left: AppLeftPadding, right: AppRightPadding, top: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "nid_fees".tr,
                      style: TextStyle(
                          fontSize: Dimensions.FONT_SIZE_DEFAULT,
                          color: SubTextColor),
                    ),
                    Container(
                      child: Image(
                          image: AssetImage(ImageConstants.nid),
                          height: 23,
                          fit: BoxFit.fitHeight),
                    ),
                  ],
                ),
                SpaceVerticalMedium(),
                Text(
                  "billing_information".tr,
                  style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      fontWeight: FontWeight.bold),
                ),
                SpaceVerticalMedium(),
                Container(
                  height: .2,
                  color: SubTextColor,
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
                          "nid_number".tr +
                              ": ${controller.nidNumberTextController.text ?? ""}",
                          style:
                              TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                        ),
                        Text(
                          "correction_type".tr +
                              ": ${controller.selectedCorrectionType.description}",
                          style:
                              TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                        ),
                        Text(
                          "notification_number".tr +
                              ": ${controller.recipientPhoneNumberController.text ?? ""}",
                          style:
                              TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      );
    }));
  }
}

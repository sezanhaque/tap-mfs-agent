import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/billpay_controller.dart';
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

class BillPayInfoConfirmScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
        child: GetBuilder<BillPayController>(builder: (billPayController) {
      return Scaffold(
        bottomNavigationBar: BottomWidget(
          children: [
            Padding(
              padding: EdgeInsets.only(
                  bottom: SizeConfig.screenHeight * FooterTextPadding),
              child: FooterButton(
                title: 'পরবর্তী ধাপ',
                onPress: () =>
                    Get.toNamed(RouteHelper.getBillAmountInputScreen()),
              ),
            ),
          ],
        ),
        appBar: CustomAppBar(title: "NID Fees"),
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
                      "NID Fees",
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
                  "Billing Information",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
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
                          "NID Number: 123467542938",
                          style:
                              TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                        ),
                        Text(
                          "Correction Type: Renewal",
                          style:
                              TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                        ),
                        Text(
                          "Notification Number: 123467542938",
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

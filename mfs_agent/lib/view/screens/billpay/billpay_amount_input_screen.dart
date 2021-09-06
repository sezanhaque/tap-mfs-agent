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
import 'package:mfs_agent/view/commonComponents/amount_tag.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/custom_app_bar.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';

class BillAmountInputScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(child: GetBuilder<BillPayController>(builder: (controller) {
      return Scaffold(
        bottomNavigationBar: BottomWidget(
          children: [
            Padding(
              padding: EdgeInsets.only(
                  bottom: SizeConfig.screenHeight * FooterTextPadding),
              child: FooterButton(
                title: 'next_step'.tr,
                onPress: controller.ammountTextController.text == ""
                    ? null
                    : () {
                  controller.checkBalanceAndFetchCharges();
                      Get.toNamed(RouteHelper.billSubmitScreen);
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
                Container(
                  height: 176,
                  decoration: BoxDecoration(
                      border: Border.all(color: RadiusColor, width: 1),
                      borderRadius: BorderRadiusMedium),
                  child: Column(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "৳ ",
                                  style: TextStyle(
                                      fontSize: Dimensions
                                          .FONT_SIZE_EXTRA_OVER_LARGE),
                                ),
                                ConstrainedBox(
                                  constraints: BoxConstraints(minWidth: 4),
                                  child: IntrinsicWidth(
                                    child: TextField(
                                      controller:
                                          controller.ammountTextController,
                                      style: TextStyle(
                                          fontSize: Dimensions
                                              .FONT_SIZE_EXTRA_OVER_LARGE),
                                      keyboardType: TextInputType.number,
                                      decoration: new InputDecoration(
                                          prefixIconConstraints: BoxConstraints(
                                            minWidth: 5,
                                            minHeight: 5,
                                          ),
                                          border: InputBorder.none,
                                          focusedBorder: InputBorder.none,
                                          enabledBorder: InputBorder.none,
                                          errorBorder: InputBorder.none,
                                          disabledBorder: InputBorder.none,
                                          contentPadding: EdgeInsets.zero,
                                          hintText: "Amount"),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Text("current_balance".tr + ": 234567")
                          ],
                        ),
                      ),
                      Container(
                        height: 43,
                        color: Green100,
                        child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: List.generate(
                                5,
                                (index) => Row(
                                      children: [
                                        SpaceHorizontalMedium(),
                                        GestureDetector(
                                          onTap: (){

                                            controller.ammountTextController.text = ((index + 1) * 100.00).toString();
                                            controller.update();
                                          },
                                          child: AmountTag(
                                              amount: ((index + 1) * 100.00)),
                                        )
                                      ],
                                    ))
                            // [
                            //   SpaceHorizontalMedium(),
                            //   AmountTag(amount: 100),
                            //   SpaceHorizontalMedium(),
                            //   AmountTag(amount: 200),
                            //   SpaceHorizontalMedium(),
                            //   AmountTag(amount: 300)
                            // ],
                            ),
                      ),
                    ],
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

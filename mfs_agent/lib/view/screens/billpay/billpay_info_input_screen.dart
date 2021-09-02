import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/billpay_controller.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/dimensions.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/custom_app_bar.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/commonComponents/shadowed_dropdown_field.dart';
import 'package:mfs_agent/view/commonComponents/shadowed_radio_button.dart';
import 'package:mfs_agent/view/commonComponents/shadowed_text_field.dart';

class BillPayInfoInputScreen extends StatelessWidget {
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
                title: 'next_step'.tr,
                onPress: () {
                  Get.toNamed(RouteHelper.getFeesInfoConfirmationScreen());
                },
              ),
            ),
          ],
        ),
        appBar: CustomAppBar(
          title: "nid_fees".tr,
        ),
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
                      style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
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
                ShadowedTextField(
                  hintText: "nid_number".tr,
                ),
                SpaceVerticalMedium(),
                ShadowedDropDownField(
                    list: List.generate(
                        5,
                        (index) => DropdownMenuItem<String>(
                              value: "a$index",
                              child: Text(
                                "a$index",
                                style: TextStyle(color: Colors.black),
                              ),
                            ))),
                SpaceVerticalMedium(),
                LayoutBuilder(
                  builder:
                      (BuildContext lcontext, BoxConstraints lconstraints) =>
                          Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ShadowedRadioButton(
                        width: ((lconstraints.maxWidth) / 2) - 12.5,
                        leadingImagePath: ImageConstants.nid,
                        text: "Text1",
                        value: 1,
                        groupValue: 3,
                        onChange: () {},
                      ),
                      ShadowedRadioButton(
                        width: ((lconstraints.maxWidth) / 2) - 12.5,
                        leadingImagePath: ImageConstants.nid,
                        text: "Text1",
                        value: 3,
                        groupValue: 3,
                        onChange: () {},
                      ),
                      // ShadowedRadioButton(
                      //   leadingImagePath: ImageConstants.nid,
                      //   text: "Text1",
                      //   value: 1,
                      //   groupValue: 3,
                      //   onChange: () {},
                      // ),
                    ],
                  ),
                ),
                SpaceVerticalMedium(),
                ShadowedTextField(
                  hintText: "notification_number".tr,
                ),
              ],
            ),
          ),
        ),
      );
    }));
  }
}

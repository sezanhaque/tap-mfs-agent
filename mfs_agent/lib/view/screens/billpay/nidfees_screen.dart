import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/billpay_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/screens/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/screens/commonComponents/footer_button.dart';
import 'package:mfs_agent/util/dimensions.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/screens/commonComponents/shadowed_dropdown_field.dart';
import 'package:mfs_agent/view/screens/commonComponents/shadowed_radio_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/shadowed_text_field.dart';

class NidFeesScreen extends StatelessWidget {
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
                onPress: () {},
              ),
            ),
          ],
        ),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 3,
          toolbarHeight: 60,
          title: Text(
            "NID Fees",
            style: TextStyle(color: SubTextColor),
          ),
          leading: Padding(
            padding: EdgeInsets.only(left: 20),
            child: Container(
              height: getProportionateScreenHeight(70),
              width: getProportionateScreenHeight(60),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
              child: Icon(
                Icons.arrow_back,
                color: Colors.green,
                size: 28,
              ),
            ),
          ),
          actions: <Widget>[
            IconButton(
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.home,
                color: SubTextColor,
                size: 28,
              ),
              onPressed: () {
                Get.toNamed(RouteHelper.getDashboardRoute());
              },
            ),
          ],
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
                      "NID Fees",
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
                  hintText: "NID Number",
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
                  hintText: "Notification Number",
                ),
              ],
            ),
          ),
        ),
      );
    }));
  }
}

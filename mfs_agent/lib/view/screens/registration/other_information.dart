import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/view/screens/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/screens/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/shadowed_dropdown_field.dart';
import 'package:mfs_agent/view/screens/commonComponents/shadowed_text_field.dart';
import 'package:mfs_agent/view/screens/commonComponents/title_text.dart';
import 'package:get/get.dart';

class OtherInformation extends StatelessWidget {
  OtherInformation({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        bottomNavigationBar: BottomWidget(
          children: [
            Padding(
              padding: EdgeInsets.only(
                  bottom: SizeConfig.screenHeight * FooterTextPadding),
              child: Column(
                children: [
                  FooterButton(
                    title: 'পরবর্তী ধাপ',
                    onPress: () {
                      //Navigator.pushNamed(context, '/trade-license');
                      Get.toNamed(RouteHelper.getTradeLicenseRoute());
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Container(
            child: Padding(
              padding: EdgeInsets.only(
                left: AppLeftPadding,
                right: AppRightPadding,
                top: 20,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CustomIconButton(
                        icon: Icons.arrow_back,
                      ),
                      TitleText(
                        textAlign: TextAlign.right,
                        text: 'Step 1/5',
                      )
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    'অন্যান্য ইনফরমেশন',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w300,
                      //color: SubTextColor,
                    ),
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  ShadowedTextField(
                    hintText: 'দোকানের নাম',
                    keyboardType: TextInputType.name,
                    onChange: null,
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  ShadowedDropDownField(
                    hintText: 'দোকানের টাইপ',
                    keyboardType: TextInputType.name,
                    onChange: null,
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  ShadowedTextField(
                    hintText: 'দোকানের ঠিকানা',
                    keyboardType: TextInputType.name,
                    onChange: null,
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ShadowedDropDownField(
                        width: (SizeConfig.screenWidth -
                                (AppLeftPadding + AppRightPadding + 7.5)) /
                            2,
                        hintText: 'বিভাগ',
                        keyboardType: TextInputType.name,
                        onChange: null,
                      ),
                      ShadowedDropDownField(
                        width: (SizeConfig.screenWidth -
                                (AppLeftPadding + AppRightPadding + 7.5)) /
                            2,
                        hintText: 'জেলা',
                        keyboardType: TextInputType.name,
                        onChange: null,
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  ShadowedDropDownField(
                    hintText: 'উপজেলা',
                    keyboardType: TextInputType.name,
                    onChange: null,
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  ShadowedDropDownField(
                    hintText: 'ইউনিয়ন',
                    keyboardType: TextInputType.name,
                    onChange: null,
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  ShadowedTextField(
                    hintText: 'কন্টাক্ট নাম্বার',
                    keyboardType: TextInputType.name,
                    onChange: null,
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  ShadowedTextField(
                    hintText: 'ট্রেড লাইসেন্স নাম্বার',
                    keyboardType: TextInputType.name,
                    onChange: null,
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  ShadowedTextField(
                    hintText: 'TIN নাম্বার',
                    keyboardType: TextInputType.name,
                    onChange: null,
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  ShadowedTextField(
                    hintText: 'Email',
                    keyboardType: TextInputType.name,
                    onChange: null,
                  ),
                  SizedBox(
                    height: 15,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

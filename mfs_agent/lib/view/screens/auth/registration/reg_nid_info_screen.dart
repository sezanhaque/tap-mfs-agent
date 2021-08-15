import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/view/screens/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/screens/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/shadowed_dropdown_field.dart';
import 'package:mfs_agent/view/screens/commonComponents/shadowed_text_field.dart';
import 'package:mfs_agent/view/screens/commonComponents/title_text.dart';
import 'package:get/get.dart';

class RegNidInfoScreen extends StatelessWidget {
  RegNidInfoScreen({Key key}) : super(key: key);

  //todo work in this screen, show values from the controller nidInfoModel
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
                    title: 'CONTINUE WITH THIS',
                    onPress: () {
                      //Navigator.pushNamed(context, '/take-selfie');
                      Get.toNamed(RouteHelper.getTakeSelfieRoute());
                    },
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  FooterButton(
                    title: 'Take PICTURE AGAIN',
                    textColor: PrimaryColor,
                    color: Colors.white,
                    onPress: () {
                      Get.toNamed(
                        RouteHelper.getTechnicalErrorRoute(
                          'nid_info_extraction_failed_message'.tr,
                          'capture_nid_again'.tr,
                          'reg_second_step',
                        ),
                      );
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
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
                    'জাতীয় পরিচয়পত্রের এর তথ্য',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w300,
                        color: SubTextColor),
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  TitleText(
                    text: 'নাম',
                    fontSize: 18,
                    color: SubTextColor,
                  ),
                  ShadowedTextField(
                    ctrl: TextEditingController(text: 'MD. Zahid Hossain'),
                    keyboardType: TextInputType.name,
                    onChange: null,
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  TitleText(
                    text: 'NID নাম্বার',
                    fontSize: 18,
                    color: SubTextColor,
                  ),
                  ShadowedTextField(
                    ctrl: TextEditingController(text: '1994269600000130'),
                    keyboardType: TextInputType.name,
                    onChange: null,
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  TitleText(
                    text: 'বাবার নাম',
                    fontSize: 18,
                    color: SubTextColor,
                  ),
                  ShadowedTextField(
                    ctrl: TextEditingController(text: 'MD. Zahid Hossain'),
                    keyboardType: TextInputType.name,
                    onChange: null,
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  TitleText(
                    text: 'মায়ের নাম',
                    fontSize: 18,
                    color: SubTextColor,
                  ),
                  ShadowedTextField(
                    ctrl: TextEditingController(text: '1994269600000130'),
                    keyboardType: TextInputType.name,
                    onChange: null,
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  TitleText(
                    text: 'স্বামী/স্ত্রীর নাম',
                    fontSize: 18,
                    color: SubTextColor,
                  ),
                  ShadowedTextField(
                    ctrl: TextEditingController(text: 'Samia Haque'),
                    keyboardType: TextInputType.name,
                    onChange: null,
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  TitleText(
                    text: 'জন্ম তারিখ',
                    fontSize: 18,
                    color: SubTextColor,
                  ),
                  ShadowedTextField(
                    ctrl: TextEditingController(text: '22/11/21'),
                    keyboardType: TextInputType.name,
                    onChange: null,
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  TitleText(
                    text: 'স্থায়ী ঠিকানা',
                    fontSize: 18,
                    color: SubTextColor,
                  ),
                  ShadowedTextField(
                    ctrl: TextEditingController(
                        text: 'House 10, Road 9, Dhanmondi, Dhaka'),
                    keyboardType: TextInputType.name,
                    onChange: null,
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  TitleText(
                    text: 'লিঙ্গ',
                    fontSize: 18,
                    color: SubTextColor,
                  ),
                  ShadowedDropDownField(
                    hintText: 'Select your gender',
                    keyboardType: TextInputType.name,
                    onChange: null,
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  TitleText(
                    text: 'নমিনির নাম',
                    fontSize: 18,
                    color: SubTextColor,
                  ),
                  ShadowedTextField(
                    ctrl: TextEditingController(text: ''),
                    keyboardType: TextInputType.name,
                    onChange: null,
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  TitleText(
                    text: 'নমিনির সাথে রিলেশন',
                    fontSize: 18,
                    color: SubTextColor,
                  ),
                  ShadowedTextField(
                    ctrl: TextEditingController(text: ''),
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

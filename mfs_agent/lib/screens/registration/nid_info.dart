import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/screens/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/screens/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/screens/commonComponents/custom_raised_button.dart';
import 'package:mfs_agent/screens/commonComponents/digit_input.dart';
import 'package:mfs_agent/screens/commonComponents/footer_button.dart';
import 'package:mfs_agent/screens/commonComponents/shadowed_text_field.dart';
import 'package:mfs_agent/screens/commonComponents/title_text.dart';

class NidInfo extends StatelessWidget {
  NidInfo({Key key}) : super(key: key);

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
                      Navigator.pushNamed(context, '/take-selfie');
                    },
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  FooterButton(
                    title: 'CAPTURE NID PICTURE AGAIN',
                    textColor: PrimaryColor,
                    color: Colors.white,
                    onPress: () {
                      //Navigator.pushNamed(context, '/technical-error');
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

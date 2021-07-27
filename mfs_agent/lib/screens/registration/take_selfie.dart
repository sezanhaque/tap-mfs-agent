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

class TakeSelfie extends StatelessWidget {
  TakeSelfie({Key key}) : super(key: key);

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
              child: FooterButton(
                title: 'সেলফি তুলুন',
                onPress: () {
                  //Navigator.pushNamed(context, '/technical-error');
                },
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
                        text: 'Step 1/5',
                      )
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  TitleText(
                    text: 'Take Your Selfie',
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  SizedBox(
                    height: 40,
                  ),
                  Container(
                    height: getProportionateScreenHeight(240),
                    //width: getProportionateScreenHeight(200),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      image: DecorationImage(
                          image: AssetImage('assets/images/selfie.png'),
                          fit: BoxFit.scaleDown),
                    ),
                  ),
                  SizedBox(
                    height: 40,
                  ),
                  TitleText(
                    text:
                        'Put your face inside the frame and make sure your photo is not blurry',
                    fontSize: 22,
                    textAlign: TextAlign.center,
                    fontWeight: FontWeight.bold,
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  TitleText(
                    text:
                        'Take in good lighting and take off your glasses, mask or cap.',
                    fontSize: 18,
                    textAlign: TextAlign.center,
                    color: SubTextColor,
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

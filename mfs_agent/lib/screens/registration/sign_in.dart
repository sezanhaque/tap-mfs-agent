import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/screens/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/screens/commonComponents/custom_raised_button.dart';
import 'package:mfs_agent/screens/commonComponents/digit_input.dart';
import 'package:mfs_agent/screens/commonComponents/footer_button.dart';
import 'package:mfs_agent/screens/commonComponents/shadowed_text_field.dart';
import 'package:mfs_agent/screens/commonComponents/title_text.dart';

class SignIn extends StatelessWidget {
  SignIn({Key key}) : super(key: key);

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
                title: 'সাইন ইন করুন',
                onPress: () {
                  //Navigator.pushNamed(context, '/operator-selection');
                },
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: SizeConfig.screenHeight * .07,
                color: Color(0xFFFCA23C),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: 15, right: 5),
                      child: Icon(
                        Icons.access_time,
                        size: 22,
                        color: Colors.white,
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TitleText(
                          text: 'Session Expired!',
                          color: Colors.white,
                          fontSize: 14,
                        ),
                        TitleText(
                          text:
                              'Your session expired due to inactivity. Please log in again. Thanks!',
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 20,
              ),
              Container(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: AppLeftPadding,
                    right: AppRightPadding,
                    top: 50,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomRaisedButton(text: 'English'),
                      SizedBox(
                        height: 30,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TitleText(
                                text: 'ট্যাপ এজেন্ট ',
                                fontSize: 35,
                                fontHeight: 1,
                              ),
                              TitleText(
                                text: 'অ্যাপে স্বাগতম ',
                                fontSize: 35,
                                fontHeight: 1,
                              ),
                            ],
                          ),
                          Container(
                            height: getProportionateScreenHeight(70),
                            width: getProportionateScreenHeight(60),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius:
                                  BorderRadius.all(Radius.circular(10)),
                              image: DecorationImage(
                                  image:
                                      AssetImage('assets/images/tap_logo.png'),
                                  fit: BoxFit.scaleDown),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 36,
                      ),
                      Text(
                        'সাইন ইন করুন আপনার ট্যাপ এজেন্ট অ্যাকাউন্টে',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w300),
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      TitleText(
                        text: 'Mobile Number',
                        fontSize: 18,
                        fontWeight: FontWeight.w300,
                        color: SubTextColor,
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      ShadowedTextField(
                        hintText: '',
                        onChange: null,
                      ),
                      SizedBox(
                        height: 15,
                      ),
                      Text(
                        'আপনার ১১ ডিজিটের নাম্বার সঠিকভাবে দিন',
                        style: TextStyle(
                            color: ErrorColor,
                            fontWeight: FontWeight.w300,
                            fontSize: 16),
                      ),
                      SizedBox(
                        height: 30,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TitleText(
                            text: 'PIN Number',
                            fontSize: 18,
                            fontHeight: 1,
                          ),
                          TitleText(
                            text: 'PIN Number দেখুন',
                            fontSize: 16,
                            fontHeight: 1,
                            color: PrimaryColor,
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Container(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DigitInput(
                                height: SizeConfig.screenHeight * 0.07,
                                width:
                                    (SizeConfig.screenWidth - (40 + 120)) / 4),
                            DigitInput(
                                height: SizeConfig.screenHeight * 0.07,
                                width:
                                    (SizeConfig.screenWidth - (40 + 120)) / 4),
                            DigitInput(
                                height: SizeConfig.screenHeight * 0.07,
                                width:
                                    (SizeConfig.screenWidth - (40 + 120)) / 4),
                            DigitInput(
                                height: SizeConfig.screenHeight * 0.07,
                                width:
                                    (SizeConfig.screenWidth - (40 + 120)) / 4),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 25,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.phone,
                            color: PrimaryColor,
                            size: 16,
                          ),
                          SizedBox(
                            width: 5,
                          ),
                          TitleText(
                            text: 'PIN ভুলে  গেছেন? কাস্টমার কেয়ার এ কল দিন',
                            color: SubTextColor,
                            fontSize: 16,
                            onPress: () {
                              Navigator.pushNamed(context, '/forget-pin');
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

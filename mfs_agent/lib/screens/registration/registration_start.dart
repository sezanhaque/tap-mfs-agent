import 'dart:ffi';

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

class RegistrationStart extends StatelessWidget {
  RegistrationStart({Key key}) : super(key: key);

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
                title: 'রেজিস্ট্রেশন শুরু করুন',
                onPress: () {
                  Navigator.pushNamed(context, '/registartion-nid-pin');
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomRaisedButton(text: 'English'),
                  SizedBox(
                    height: 40,
                  ),
                  Container(
                      //color: BtnDisableColor,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(20)),
                        color: BtnDisableColor,
                      ),
                      child: Padding(
                        padding:
                            EdgeInsets.symmetric(vertical: 30, horizontal: 20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              height: getProportionateScreenHeight(70),
                              width: getProportionateScreenHeight(60),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius:
                                    BorderRadius.all(Radius.circular(10)),
                                image: DecorationImage(
                                    image: AssetImage(
                                        'assets/images/tap_logo.png'),
                                    fit: BoxFit.scaleDown),
                              ),
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            TitleText(
                              text:
                                  '‘ট্রাস্ট আজিয়াটা পে’ অ্যাপ এর রেজিস্ট্রেশন পোর্টালে আপনাকে স্বাগতম',
                              textAlign: TextAlign.center,
                              fontSize: 18,
                              color: kPrimaryColor,
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            TitleText(
                              text:
                                  'সম্পূর্ণ রেজিস্ট্রেশন প্রক্রিয়া সম্পন্ন করার জন্য অনুগ্রহ করে নিচের দরকারি কাগজপত্র আপনার সাথে রাখুন',
                              textAlign: TextAlign.center,
                              fontSize: 14,
                            ),
                            SizedBox(
                              height: 50,
                            ),
                            Padding(
                              padding: EdgeInsets.only(left: 40),
                              child: Column(
                                children: [
                                  IconText(
                                    image: 'assets/images/nid.png',
                                    message: 'জাতীয় পরিচয়পত্র',
                                  ),
                                  SizedBox(
                                    height: 20,
                                  ),
                                  IconText(
                                    image: 'assets/images/trade.png',
                                    message: 'ট্রেড লাইসেন্সের ছবি',
                                  ),
                                  SizedBox(
                                    height: 20,
                                  ),
                                  IconText(
                                    image: 'assets/images/tin.png',
                                    message: 'টিন সার্টিফিকেটের ছবি',
                                  ),
                                  SizedBox(
                                    height: 20,
                                  ),
                                  IconText(
                                    image: 'assets/images/shop.png',
                                    message: 'দোকানের ছবি',
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class IconText extends StatelessWidget {
  String image;
  String message;
  Color color = Color(0xFF006E2D);

  IconText({
    Key key,
    this.message,
    this.image,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Padding(
          padding: EdgeInsets.only(right: 8),
          child: Center(
            child: Container(
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  image: DecorationImage(
                    image: AssetImage(image),
                  )),
              height: getProportionateScreenHeight(35),
              width: getProportionateScreenHeight(35),
              //child: Icon(icon),
            ),
            // Container(
            //                   height: getProportionateScreenHeight(70),
            //                   width: getProportionateScreenHeight(60),
            //                   decoration: BoxDecoration(
            //                     color: Colors.white,
            //                     borderRadius:
            //                         BorderRadius.all(Radius.circular(10)),
            //                     image: DecorationImage(
            //                         image: AssetImage(
            //                             'assets/images/tap_logo.png'),
            //                         fit: BoxFit.scaleDown),
            //                   ),
            //                 ),
          ),
        ),
        TitleText(
          text: message,
          fontSize: 18,
          fontHeight: 1,
        ),
      ],
    );
  }
}

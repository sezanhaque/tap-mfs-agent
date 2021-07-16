import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/models/static_data.dart';
import 'package:mfs_agent/screens/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/screens/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/screens/commonComponents/digit_input.dart';
import 'package:mfs_agent/screens/commonComponents/footer_button.dart';
import 'package:mfs_agent/screens/commonComponents/shadowed_text_field.dart';

class OtpInput extends StatefulWidget {
  OtpInput({Key key}) : super(key: key);

  @override
  _OtpInputState createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  Color borderColor = Color(0xFFC2C2C2);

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
                title: 'পরবর্তী ধাপ',
                onPress: () {
                  Navigator.pushNamed(context, '/terms-conditions');
                },
              ),
            ),
          ],
        ),
        body: Container(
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
                CustomIconButton(
                  icon: Icons.arrow_back,
                ),
                SizedBox(
                  height: 20,
                ),
                Text(
                  'আপনার নাম্বারে 6 ডিজিটের যে ওটিপি পাঠানো হয়েছে সেটি এখানে লিখুন',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w300,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(
                  height: 20,
                ),
                Container(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DigitInput(
                          height: SizeConfig.screenHeight * 0.06,
                          width: (SizeConfig.screenWidth - (40 + 50)) / 6),
                      DigitInput(
                          height: SizeConfig.screenHeight * 0.06,
                          width: (SizeConfig.screenWidth - (40 + 50)) / 6),
                      DigitInput(
                          height: SizeConfig.screenHeight * 0.06,
                          width: (SizeConfig.screenWidth - (40 + 50)) / 6),
                      DigitInput(
                          height: SizeConfig.screenHeight * 0.06,
                          width: (SizeConfig.screenWidth - (40 + 50)) / 6),
                      DigitInput(
                          height: SizeConfig.screenHeight * 0.06,
                          width: (SizeConfig.screenWidth - (40 + 50)) / 6),
                      DigitInput(
                          height: SizeConfig.screenHeight * 0.06,
                          width: (SizeConfig.screenWidth - (40 + 50)) / 6),
                    ],
                  ),
                ),
                SizedBox(
                  height: 35,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      '00.22',
                      style: TextStyle(
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(
                      width: 10,
                    ),
                    SizedBox(
                      height: 14,
                      width: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(PrimaryColor),
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 30,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'OTP পান নি? ',
                      style: TextStyle(
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      'রিসেন্ড OTP',
                      style: TextStyle(
                        color: PrimaryColor,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/models/static_data.dart';
import 'package:mfs_agent/screens/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/screens/commonComponents/custom_icon_button.dart';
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
                      DigitInput(),
                      DigitInput(),
                      DigitInput(),
                      DigitInput(),
                      DigitInput(),
                      DigitInput(),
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

class DigitInput extends StatelessWidget {
  double width = (SizeConfig.screenWidth - (40 + 50)) / 6;
  DigitInput({
    Key key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: SizeConfig.screenHeight * 0.06,
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(TextFieldBorderRadious),
          bottom: Radius.circular(TextFieldBorderRadious),
        ),
        boxShadow: [
          BoxShadow(
            color: RadiusColor.withOpacity(.5),
            spreadRadius: .5,
            blurRadius: 1,
            offset: const Offset(1, 1),
          ),
        ],
      ),
      child: TextField(
        controller: TextEditingController(),
        keyboardType: TextInputType.number,
        cursorColor: Colors.black,
        style: TextStyle(
            color: Colors.black, fontSize: 22, fontWeight: FontWeight.w400),
        obscureText: false,
        decoration: InputDecoration(
          filled: true,
          fillColor: TextFieldFillColor,
          hintText: '',
          hintStyle: TextFieldPlaceholderStyle,
          contentPadding: EdgeInsets.only(left: width / 3),
          focusedBorder: TextFieldInputBorder(),
          enabledBorder: TextFieldInputBorder(),
        ),
        onChanged: null,
      ),
    );
  }
}

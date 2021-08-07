import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/screens/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/screens/commonComponents/footer_button.dart';

class UserStatus2 extends StatelessWidget {
  const UserStatus2({Key key}) : super(key: key);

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
                onPress: () {},
              ),
            ),
          ],
        ),
        body: Container(
          child: Padding(
            padding: EdgeInsets.only(
              left: AppLeftPadding,
              right: AppRightPadding,
              top: 80,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'আপনার মোবাইল নাম্বার দিন',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w300),
                ),
                SizedBox(
                  height: 20,
                ),
                Container(
                  height: SizeConfig.screenHeight * TextFeildHeight,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(TextFieldBorderRadious),
                      bottom: Radius.circular(TextFieldBorderRadious),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: TextFieldBorderColor.withOpacity(.5),
                        blurRadius: 1,
                        offset: const Offset(2, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: TextEditingController(),
                    keyboardType: TextInputType.number,
                    cursorColor: Colors.black,
                    style: TextFieldTextStyle,
                    obscureText: false,
                    decoration: InputDecoration(
                        filled: true,
                        fillColor: TextFieldFillColor,
                        hintText: 'Mobile Number',
                        hintStyle: TextFieldPlaceholderStyle,
                        contentPadding: EdgeInsets.symmetric(
                            vertical: TextfieldVerticalPadding,
                            horizontal: TextfieldHorizontalPadding),
                        focusedBorder: TextFieldInputBorder(),
                        enabledBorder: TextFieldInputBorder(),
                        suffixIcon: Icon(
                          Icons.error,
                          color: ErrorColor,
                        )),
                    onChanged: null,
                  ),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

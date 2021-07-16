import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/models/static_data.dart';
import 'package:mfs_agent/screens/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/screens/commonComponents/confirm_dialog.dart';
import 'package:mfs_agent/screens/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/screens/commonComponents/footer_button.dart';
import 'package:mfs_agent/screens/commonComponents/shadowed_text_field.dart';
import 'package:mfs_agent/screens/commonComponents/title_text.dart';

class TermsConditions extends StatefulWidget {
  TermsConditions({Key key}) : super(key: key);

  @override
  _TermsConditionsState createState() => _TermsConditionsState();
}

class _TermsConditionsState extends State<TermsConditions> {
  Color borderColor = Color(0xFFC2C2C2);
  bool agreed = false;

  void _showConfirmApply(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return ConfirmDialog(
          title: "Are you sure you want to apply for this job?",
          header: "Apply",
          positiveBtn: "Yes",
          negativeBtn: "No",
          negativePressed: () {
            Navigator.of(context).pop();
          },
          positivePressed: () async {
            Navigator.of(context).pop();
          },
        );
      },
    );
  }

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
                  _showConfirmApply(context);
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
                  'Terms & Conditions',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w300,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(
                  height: 20,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: Text(
                      'Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam nonumy eirmod tempor invidunt ut labore et dolore magna aliquyam erat, sed diam voluptua. At vero eos et accusam et justo duo dolores et ea rebum. Stet clita kasd gubergren, no sea takimata sanctus est Lorem ipsum dolor sit amet. Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam nonumy eirmod tempor invidunt ut labore et dolore magna aliquyam erat, sed diam voluptua. At vero eos et accusam et justo duo dolores et ea rebum. Stet clita kasd gubergren, no sea takimata sanctus est Lorem ipsum dolor sit amet. Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam nonumy eirmod tempor invidunt ut labore et dolore magna aliquyam erat, sed. Stet clita kasd gubergren, no sea takimata sanctus est Lorem ipsum dolor sit amet. Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam nonumy eirmod tempor invidunt ut labore et dolore magna aliquyam erat, sed',
                      style: TextStyle(
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      transform: Matrix4.translationValues(-2, 0.0, 0.0),
                      height: 30.0,
                      width: 24.0,
                      child: Checkbox(
                        checkColor: Colors.white,
                        activeColor: PrimaryColor,
                        value: agreed,
                        onChanged: (bool value) {
                          setState(() {
                            agreed = value;
                          });
                        },
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: TitleText(
                        text: 'I agree to the terms & conditions. ',
                        fontSize: 18,
                        fontWeight: FontWeight.w400,
                        onPress: () {
                          setState(() {
                            agreed = agreed ? false : true;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),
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

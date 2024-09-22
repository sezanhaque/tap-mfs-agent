import 'package:agentapp/controller/localization_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/custom_raised_button.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/commonComponents/title_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class ForgetPin extends StatelessWidget {
  ForgetPin({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        // bottomNavigationBar: BottomWidget(
        //   children: [
        //     Padding(
        //       padding: EdgeInsets.only(
        //           bottom: SizeConfig.screenHeight * FooterTextPadding),
        //       child: FooterButton(
        //         title: 'সাইন ইন করুন',
        //         onPress: () {
        //           Navigator.pushNamed(context, '/operator-selection');
        //         },
        //       ),
        //     ),
        //   ],
        // ),
        body: SingleChildScrollView(
          child: Container(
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
                  CustomRaisedButton(
                    text: 'language_toggle'.tr,
                    onTap: () {
                      Get.find<LocalizationController>().toggleLanguage();
                    },
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        height: getProportionateScreenHeight(110),
                        width: getProportionateScreenHeight(130),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                          image: DecorationImage(
                              image: AssetImage(ImageConstants.lock),
                              fit: BoxFit.cover),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  TitleText(
                    text: 'forgot_pin'.tr,
                    fontSize: 18,
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  TitleText(
                    text:
                        'Don\'t worry, we\'ve got your back! Just call our helpline using the mobile number you have registered on your trustaxiatapay account. ',
                    fontSize: 14,
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  TitleText(
                    text:
                        'During the conversation, please share the following with our customer service agent to authorize a PIN reset:',
                    fontSize: 14,
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  NumberedText(
                    number: '1',
                    message: 'Your NID card number',
                  ),
                  SizedBox(
                    height: 12,
                  ),
                  NumberedText(
                    number: '2',
                    message: 'Your account balance & transaction details',
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  RichText(
                    text: TextSpan(
                      text:
                          'Once the conversation is over, we will send you a new PIN ',
                      style: RichTextNormaStyle,
                      children: [
                        TextSpan(text: 'via SMS.', style: RichTextBoldStyle),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 12,
                  ),
                  RichText(
                    text: TextSpan(
                      text: 'Upon your next sign in, please enter the ',
                      style: RichTextNormaStyle,
                      children: [
                        TextSpan(text: 'new PIN', style: RichTextBoldStyle),
                        TextSpan(
                            text: ' to log in.', style: RichTextNormaStyle),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 12,
                  ),
                  Container(
                    color: Color(0xFFF4F4F4),
                    child: Padding(
                      padding: EdgeInsets.all(10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RichText(
                            text: TextSpan(
                              text: 'Please Note: ',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                                height: 1.5,
                              ),
                              children: [
                                TextSpan(
                                    text: 'This is a',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.black,
                                      fontWeight: FontWeight.w400,
                                      height: 1.5,
                                    )),
                                TextSpan(
                                    text: ' default PIN',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                      height: 1.5,
                                    )),
                                TextSpan(
                                    text: ' assigned to you.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.black,
                                      fontWeight: FontWeight.w400,
                                      height: 1.5,
                                    )),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 12,
                          ),
                          RichText(
                            text: TextSpan(
                              text:
                                  'To maximize security, we highly recommend you ',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black,
                                fontWeight: FontWeight.w400,
                                height: 1.5,
                              ),
                              children: [
                                TextSpan(
                                    text: 'change this PIN',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                      height: 1.5,
                                    )),
                                TextSpan(
                                    text:
                                        '  and set up a new one immediately after logging in. This can be done from the',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.black,
                                      fontWeight: FontWeight.w400,
                                      height: 1.5,
                                    )),
                                TextSpan(
                                    text: ' profile',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                      height: 1.5,
                                    )),
                                TextSpan(
                                    text: ' Tab. Thank you.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.black,
                                      fontWeight: FontWeight.w400,
                                      height: 1.5,
                                    )),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 12,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        style: ButtonStyle(
                          visualDensity: VisualDensity.compact,
                          padding: WidgetStateProperty.all<EdgeInsets>(
                              EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 15)),
                          elevation: WidgetStateProperty.all<double>(1),
                          backgroundColor:
                              WidgetStateProperty.all<Color>(PrimaryColor),
                          shape:
                              WidgetStateProperty.all<RoundedRectangleBorder>(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                              //side: BorderSide(color: PrimaryColor) // Uncomment if needed
                            ),
                          ),
                        ),
                        onPressed: () async {
                          String url =
                              'tel:' + AppConstants.CUSTOMER_CARE_NUMBER;
                          await launch(url);
                                                },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.phone,
                              size: 16,
                              color: Colors.white,
                            ),
                            SizedBox(
                              width: 5,
                            ),
                            TitleText(
                              text: 'Call Customer Care',
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ],
                        ),
                      ),
                    ],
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

class NumberedText extends StatelessWidget {
  String? number;
  String? message;
  Color color = Color(0xFF006E2D);

  NumberedText({
    Key? key,
    this.message,
    this.number,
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
                color: BtnDisableColor,
              ),
              height: 25,
              width: 25,
              child: TitleText(
                text: number,
                textAlign: TextAlign.center,
                color: color,
              ),
            ),
          ),
        ),
        TitleText(
          text: message,
          fontSize: 14,
          fontHeight: 1,
        ),
      ],
    );
  }
}

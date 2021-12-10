import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/user_status_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/commonComponents/title_text.dart';
import 'package:webview_flutter/webview_flutter.dart';

class TermsConditionsScreen extends StatefulWidget {
  TermsConditionsScreen({Key key}) : super(key: key);

  @override
  _TermsConditionsScreenState createState() => _TermsConditionsScreenState();
}

class _TermsConditionsScreenState extends State<TermsConditionsScreen> {
  Color borderColor = Color(0xFFC2C2C2);
  WebViewController _webViewController;

  /*void _showConfirmApply(BuildContext context) {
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
  }*/

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
        child: GetBuilder<UserStatusController>(initState: (_) {
      Get.find<UserStatusController>().agreedToTerms = false;
    }, builder: (userStatusController) {
      return Scaffold(
        resizeToAvoidBottomInset: false,
        bottomNavigationBar: BottomWidget(
          children: [
            Padding(
              padding: EdgeInsets.only(
                  bottom: SizeConfig.screenHeight * FooterTextPadding),
              child: FooterButton(
                title: 'next'.tr,
                onPress: () {
                  if (userStatusController.agreedToTerms) {
                    userStatusController.saveUserMobileNumber();
                    userStatusController.saveUserMno();
                    Get.offAllNamed(
                      RouteHelper.getSignInRoute(
                        userStatusController.mobileNumber.value,
                      ),
                    );
                  }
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
                  onPressed: () {
                    Get.back();
                  },
                ),
                SizedBox(
                  height: 20,
                ),
                Text(
                  'terms_and_conditions'.tr,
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
                    child: Container(
                      height: SizeConfig.screenHeight * 0.8,
                      width: SizeConfig.screenWidth,
                      child: WebView(
                        initialUrl: AppConstants.TERMS_AND_CONDITIONS_URL,
                        javascriptMode: JavascriptMode.unrestricted,
                        zoomEnabled: true,
                        // onWebViewCreated:
                        //     (WebViewController webViewController) {
                        //   _webViewController = webViewController;
                        // },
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
                        value: userStatusController.agreedToTerms,
                        onChanged: (bool value) {
                          userStatusController.agreeToTerms(value);
                        },
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: TitleText(
                        text: 'i_agree_terms'.tr,
                        fontSize: 18,
                        fontWeight: FontWeight.w400,
                        onPress: () {
                          userStatusController.toggleAgreeToTerms();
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
      );
    }));
  }
}

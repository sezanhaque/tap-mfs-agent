import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/customer_onboarding_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/commonComponents/title_text.dart';
import 'package:webview_flutter/webview_flutter.dart';

class CustomerRegTermsConditionsScreen extends StatefulWidget {
  CustomerRegTermsConditionsScreen({Key key}) : super(key: key);

  @override
  _CustomerRegTermsConditionsScreenState createState() =>
      _CustomerRegTermsConditionsScreenState();
}

class _CustomerRegTermsConditionsScreenState
    extends State<CustomerRegTermsConditionsScreen> {
  Color borderColor = Color(0xFFC2C2C2);
  WebViewController _webViewController;

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
        child: GetBuilder<CustomerOnboardingController>(
            initState: (_) {},
            builder: (onboardingController) {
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
                          if (onboardingController.agreedToTerms) {
                            Get.toNamed(
                              RouteHelper.getCustomerRegOtherInfoRoute(),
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
                                initialUrl: onboardingController.getTermsUrl(),
                                javascriptMode: JavascriptMode.unrestricted,
                                onWebViewCreated:
                                    (WebViewController webViewController) {
                                  _webViewController = webViewController;
                                },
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
                              transform:
                                  Matrix4.translationValues(-2, 0.0, 0.0),
                              height: 30.0,
                              width: 24.0,
                              child: Checkbox(
                                checkColor: Colors.white,
                                activeColor: PrimaryColor,
                                value: onboardingController.agreedToTerms,
                                onChanged: (bool value) {
                                  onboardingController.agreeToTerms(value);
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
                                  onboardingController.toggleAgreeToTerms();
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

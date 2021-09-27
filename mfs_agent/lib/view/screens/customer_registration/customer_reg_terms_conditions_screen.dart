import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/customer_onboarding_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/commonComponents/title_text.dart';

class CustomerRegTermsConditionsScreen extends StatefulWidget {
  CustomerRegTermsConditionsScreen({Key key}) : super(key: key);

  @override
  _CustomerRegTermsConditionsScreenState createState() =>
      _CustomerRegTermsConditionsScreenState();
}

class _CustomerRegTermsConditionsScreenState
    extends State<CustomerRegTermsConditionsScreen> {
  Color borderColor = Color(0xFFC2C2C2);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
        child: GetBuilder<CustomerOnboardingController>(initState: (_) {
      Get.find<CustomerOnboardingController>().agreedToTerms = false;
    }, builder: (onboardController) {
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
                  //_showConfirmApply(context);
                  //Navigator.pushNamed(context, '/sign-in');
                  //Get.toNamed(RouteHelper.getSignInRoute());
                  if (onboardController.agreedToTerms) {
                    Get.toNamed(
                      RouteHelper.getCustomerRegOtherInfoRoute(
                        AppConstants.REG_E_KYC,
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
                    Navigator.pop(context);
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
                        value: onboardController.agreedToTerms,
                        onChanged: (bool value) {
                          onboardController.agreeToTerms(value);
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
                          onboardController.toggleAgreeToTerms();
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

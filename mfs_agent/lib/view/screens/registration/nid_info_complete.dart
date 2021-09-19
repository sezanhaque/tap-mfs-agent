import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/localization_controller.dart';
import 'package:mfs_agent/controller/registration_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/custom_raised_button.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/commonComponents/title_text.dart';

class NidInfoComplete extends StatelessWidget {
  NidInfoComplete({Key key}) : super(key: key);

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
                title: 'rest_of_the_reg'.tr,
                onPress: () {
                  var mobileNumber =
                      Get.find<RegistrationController>().getUserMobileNumber();
                  Get.offAllNamed(RouteHelper.getSignInRoute(mobileNumber));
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
                  CustomRaisedButton(
                    text: 'language_toggle'.tr,
                    onTap: () {
                      Get.find<LocalizationController>().toggleLanguage();
                    },
                  ),
                  SizedBox(
                    height: 100,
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
                                    image:
                                        AssetImage('assets/image/tap_logo.png'),
                                    fit: BoxFit.scaleDown),
                              ),
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            TitleText(
                              text: 'thanks_for_info'.tr,
                              textAlign: TextAlign.center,
                              fontSize: 18,
                              color: kPrimaryColor,
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            TitleText(
                              text: 'result_will_be_delivered'.tr,
                              textAlign: TextAlign.center,
                              fontSize: 14,
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            TitleText(
                              text: 'request_to_provide_rest_of_the_info '.tr,
                              textAlign: TextAlign.center,
                              fontSize: 14,
                            ),
                            SizedBox(
                              height: 50,
                            ),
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

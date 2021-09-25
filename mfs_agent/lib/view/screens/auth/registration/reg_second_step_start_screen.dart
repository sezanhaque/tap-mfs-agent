import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/localization_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/custom_raised_button.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/commonComponents/icon_text.dart';
import 'package:mfs_agent/view/commonComponents/title_text.dart';

class RegSecondStepStartScreen extends StatelessWidget {
  RegSecondStepStartScreen({Key key}) : super(key: key);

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
                title: 'start_registration_process'.tr,
                onPress: () {
                  Get.toNamed(RouteHelper.getRegistrationNidPinRoute());
                },
              ),
            ),
            // Text(
            //   'reg_second_step_footer_msg'.tr,
            //   style: TextStyle(fontSize: 8, color: SubTextColor),
            // )
          ],
        ),
        body: SingleChildScrollView(
          child: Container(
            child: Padding(
              padding: EdgeInsets.only(
                  left: AppLeftPadding,
                  right: AppRightPadding,
                  top: 20,
                  bottom: 20),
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
                                    image: AssetImage(ImageConstants.logo_tap),
                                    fit: BoxFit.scaleDown),
                              ),
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            TitleText(
                              text: 'welcome_to_tap_reg_portal'.tr,
                              textAlign: TextAlign.center,
                              fontSize: 18,
                              color: kPrimaryColor,
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            TitleText(
                              text: 'reg_second_step_instruction'.tr,
                              textAlign: TextAlign.center,
                              fontSize: 14,
                            ),
                            SizedBox(
                              height: 30,
                            ),
                            Container(
                              height: 1,
                              color: Colors.white,
                            ),
                            SizedBox(
                              height: 30,
                            ),
                            Padding(
                              padding: EdgeInsets.only(left: 40),
                              child: Column(
                                children: [
                                  IconText(
                                    image: ImageConstants.nid,
                                    message: 'nid'.tr,
                                  ),
                                  SizedBox(
                                    height: 20,
                                  ),
                                  IconText(
                                    image: ImageConstants.selfie,
                                    message: 'your_selfie'.tr,
                                  ),
                                  SizedBox(
                                    height: 20,
                                  ),
                                  IconText(
                                    image: ImageConstants.trade,
                                    message: 'photo_of_trade_lic'.tr,
                                  ),
                                  SizedBox(
                                    height: 20,
                                  ),
                                  IconText(
                                    image: ImageConstants.tin,
                                    message: 'photo_of_tin_cert'.tr,
                                  ),
                                  SizedBox(
                                    height: 20,
                                  ),
                                  IconText(
                                    image: ImageConstants.shop,
                                    message: 'photo_of_shop'.tr,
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

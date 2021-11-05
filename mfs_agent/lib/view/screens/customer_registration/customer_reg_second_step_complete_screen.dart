import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/customer_onboarding_controller.dart';
import 'package:mfs_agent/controller/localization_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/custom_raised_button.dart';
import 'package:mfs_agent/view/commonComponents/title_text.dart';

class CustomerRegSecondStepCompleteScreen extends StatelessWidget {
  CustomerRegSecondStepCompleteScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<CustomerOnboardingController>(
        builder: (onBoardingController) {
          return Scaffold(
            resizeToAvoidBottomInset: false,
            bottomNavigationBar: BottomWidget(
              children: [
                InkWell(
                  onTap: () {
                    onBoardingController.resetData();
                    Get.offAllNamed(RouteHelper.getDashboardRoute());
                  },
                  child: Ink(
                    child: Column(
                      children: [
                        Icon(
                          Icons.home,
                          size: 50,
                          color: kPrimaryColor,
                        ),
                        Text(
                          'home'.tr,
                          style: TextStyle(color: kPrimaryColor, fontSize: 20),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            body: WillPopScope(
              onWillPop: () async {
                return false;
              },
              child: SingleChildScrollView(
                child: Container(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: AppLeftPadding,
                      right: AppRightPadding,
                      top: 20,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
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
                            padding: EdgeInsets.symmetric(
                                vertical: 30, horizontal: 20),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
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
                                            AssetImage(ImageConstants.logo_tap),
                                        fit: BoxFit.scaleDown),
                                  ),
                                ),
                                SizedBox(
                                  height: 10,
                                ),
                                TitleText(
                                  text: 'customer_reg_successfully_complete'.tr,
                                  textAlign: TextAlign.center,
                                  fontSize: 18,
                                  color: kPrimaryColor,
                                ),
                                SizedBox(
                                  height: 10,
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(20.0),
                                  child: TitleText(
                                    text: 'customer_scrutiny_nid_msg'.tr,
                                    textAlign: TextAlign.center,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

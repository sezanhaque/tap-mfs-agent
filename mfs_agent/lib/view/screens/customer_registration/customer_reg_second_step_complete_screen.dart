import 'package:agentapp/controller/customer_onboarding_controller.dart';
import 'package:agentapp/controller/localization_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/bottom_widget.dart';
import 'package:agentapp/view/commonComponents/custom_raised_button.dart';
import 'package:agentapp/view/commonComponents/title_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomerRegSecondStepCompleteScreen extends StatelessWidget {
  CustomerRegSecondStepCompleteScreen({Key? key}) : super(key: key);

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
            body: PopScope(
              onPopInvokedWithResult: (didPop, result) => () async {
                if (didPop) {
                  return;
                }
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
                            color: GridColor2,
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: 30, horizontal: 20),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  height: getProportionateScreenHeight(80),
                                  width: getProportionateScreenHeight(80),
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

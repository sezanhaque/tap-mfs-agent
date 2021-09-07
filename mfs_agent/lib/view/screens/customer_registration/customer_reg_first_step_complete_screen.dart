import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/registration_controller.dart';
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

class CustomerRegFirstStepCompleteScreen extends StatelessWidget {
  final String regType;

  CustomerRegFirstStepCompleteScreen(this.regType, {Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<RegistrationController>(
        builder: (regController) {
          return Scaffold(
            resizeToAvoidBottomInset: false,
            bottomNavigationBar: BottomWidget(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                      bottom: SizeConfig.screenHeight * FooterTextPadding),
                  child: FooterButton(
                    title: 'complete_reg'.tr,
                    onPress: () {
                      Get.toNamed(
                        RouteHelper.getCustomerRegNidInstructionRoute(),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                      bottom: SizeConfig.screenHeight * FooterTextPadding),
                  child: FooterButton(
                    title: 'home'.tr,
                    textColor: PrimaryColor,
                    color: Colors.white,
                    onPress: () {
                      Get.offAllNamed(RouteHelper.getDashboardRoute());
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
                      CustomRaisedButton(text: 'language_toggle'.tr),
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
                          padding: EdgeInsets.symmetric(
                              vertical: 30, horizontal: 20),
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
                                          AssetImage(ImageConstants.logo_tap),
                                      fit: BoxFit.scaleDown),
                                ),
                              ),
                              SizedBox(
                                height: 10,
                              ),
                              TitleText(
                                text: 'customer_account_done'.tr,
                                textAlign: TextAlign.center,
                                fontSize: 18,
                                color: kPrimaryColor,
                              ),
                              SizedBox(
                                height: 10,
                              ),
                              TitleText(
                                text: 'provide_below_info'.tr,
                                textAlign: TextAlign.center,
                                fontSize: 14,
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              Padding(
                                padding: EdgeInsets.only(left: 40),
                                child: Column(
                                  children: [
                                    IconText(
                                      image: 'assets/image/nid.png',
                                      message: 'digital_nid_copy'.tr,
                                    ),
                                    SizedBox(
                                      height: 20,
                                    ),
                                    IconText(
                                      image: 'assets/image/photo.png',
                                      message: 'customer_digital_image'.tr,
                                    ),
                                  ],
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
          );
        },
      ),
    );
  }
}

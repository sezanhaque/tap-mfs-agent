import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/customer_onboarding_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/custom_app_bar.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/commonComponents/shadowed_dropdown_field.dart';
import 'package:mfs_agent/view/commonComponents/shadowed_text_field.dart';
import 'package:mfs_agent/view/commonComponents/svg_icon.dart';

class CustomerRegOtherInfoScreen extends StatelessWidget {
  const CustomerRegOtherInfoScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<CustomerOnboardingController>(
        builder: (onboardController) {
          return Scaffold(
            appBar: CustomAppBar(
              title: 'customer_registration'.tr,
              timesToBack: 2,
              actionButtons: [],
            ),
            resizeToAvoidBottomInset: false,
            bottomNavigationBar: BottomWidget(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                      bottom: SizeConfig.screenHeight * FooterTextPadding),
                  child: Column(
                    children: [
                      FooterButton(
                        title: 'next'.tr,
                        onPress: () {
                          registerCustomer(onboardController);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            body: WillPopScope(
              onWillPop: () async {
                Get.close(2);
                return false;
              },
              child: SingleChildScrollView(
                child: Container(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 20,
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                          left: AppLeftPadding,
                          right: AppRightPadding,
                        ),
                        child: Column(
                          children: [
                            Text(
                              'other_info'.tr,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w300,
                                //color: SubTextColor,
                              ),
                            ),
                            SizedBox(
                              height: 15,
                            ),
                            ShadowedTextField(
                              hintText: 'name'.tr,
                              inputFormatters: <TextInputFormatter>[
                                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z.]')),
                              ],
                              keyboardType: TextInputType.name,
                              onChange: (value) {
                                onboardController.name = value;
                              },
                            ),
                            SizedBox(
                              height: 15,
                            ),
                            ShadowedDropDownField(
                              icon: SvgIcon(
                                iconpath: ImageConstants.ARROW_DOWN_GREEN,
                                color: PrimaryColor,
                                height: 16,
                              ),
                              //value: onboardController.gender,
                              list: onboardController.getGenderList(),
                              hintText: 'gender'.tr,
                              keyboardType: TextInputType.name,
                              onChange: (value) {
                                onboardController.gender = value;
                              },
                            ),
                            SizedBox(
                              height: 15,
                            ),
                            ShadowedTextField(
                              hintText: 'occupation'.tr,
                              keyboardType: TextInputType.name,
                              onChange: (value) {
                                onboardController.occupation = value;
                              },
                            ),
                            SizedBox(
                              height: 15,
                            ),
                          ],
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

  void registerCustomer(CustomerOnboardingController controller) {
    if (controller.isOtherInputsValid()) {
      /*
        * call the registration API,
        * if susccess, go to next step,
        * if failed, get the pin again.try
       * */
      controller.registerCustomer().then(
        (status) async {
          if (status.isSuccess) {
            Get.offNamed(
              RouteHelper.getCustomerRegNidCameraRoute(
                AppConstants.REG_IMAGE_TYPE_NID_FRONT,
              ),
            );
          } else {
            Get.toNamed(
              RouteHelper.getTechnicalErrorRoute(
                status.message,
                'try_again'.tr,
                AppConstants.CUST_REG_BASIC_STEP,
              ),
            );
          }
        },
      );
    }
  }
}

import 'package:agentapp/controller/customer_onboarding_controller.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/bottom_widget.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:agentapp/view/commonComponents/shadowed_dropdown_field.dart';
import 'package:agentapp/view/commonComponents/shadowed_text_field.dart';
import 'package:agentapp/view/commonComponents/svg_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class CustomerRegOtherInfoScreen extends StatelessWidget {
  const CustomerRegOtherInfoScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<CustomerOnboardingController>(
        builder: (onboardController) {
          return Scaffold(
            resizeToAvoidBottomInset: true,
            appBar: CustomAppBar(
              title: 'customer_registration'.tr,
              timesToBack: 2,
              actionButtons: [],
            ),
            body: Container(
              child: Padding(
                padding: EdgeInsets.only(
                  left: AppLeftPadding,
                  right: AppRightPadding,
                  top: 20,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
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
                          hintText: 'first_name'.tr,
                          inputFormatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.allow(
                                RegExp(nameRegexPattern)),
                          ],
                          keyboardType: TextInputType.name,
                          onChange: (value) {
                            onboardController.name = value;
                          },
                        ),
                        SizedBox(
                          height: 15,
                        ),
                        ShadowedTextField(
                          hintText: 'last_name'.tr,
                          inputFormatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.allow(
                                RegExp(nameRegexPattern)),
                          ],
                          keyboardType: TextInputType.name,
                          onChange: (value) {
                            onboardController.lastName = value;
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
                        ShadowedDropDownField(
                          icon: SvgIcon(
                            iconpath: ImageConstants.ARROW_DOWN_GREEN,
                            color: PrimaryColor,
                            height: 16,
                          ),
                          //value: onboardController.gender,
                          list: onboardController.getOccupationList(),
                          hintText: 'occupation'.tr,
                          keyboardType: TextInputType.name,
                          onChange: (value) {
                            onboardController.occupation = value;
                          },
                        ),
                        // ShadowedTextField(
                        //   hintText: 'occupation'.tr,
                        //   keyboardType: TextInputType.name,
                        //   onChange: (value) {
                        //     onboardController.occupation = value;
                        //   },
                        // ),
                        SizedBox(
                          height: 15,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            bottomNavigationBar: BottomWidget(
              bottomPadding: SizeConfig.screenHeight! * FooterTextPadding,
              children: [
                !Get.find<CustomerOnboardingController>().isLoading
                    ? FooterButton(
                        title: 'next'.tr,
                        onPress: () {
                          registerCustomer(onboardController);
                        },
                      )
                    : Center(child: CircularProgressIndicator()),
              ],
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

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/customer_onboarding_controller.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/common_appbar.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/commonComponents/shadowed_dropdown_field.dart';
import 'package:mfs_agent/view/commonComponents/shadowed_text_field.dart';

class CustomerRegOtherInfoScreen extends StatelessWidget {
  final String regType;

  const CustomerRegOtherInfoScreen(this.regType, {Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<CustomerOnboardingController>(
        builder: (onboardController) {
          return Scaffold(
            appBar: CommonAppBar(
              text: 'customer_reg'.tr,
              backTimes: 2, //close 2 screens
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
                          if (onboardController.isOtherInputsValid(regType)) {
                            if (isPaperKyc(regType)) {
                              //this is for paper kyc, not used for now
                              onboardController
                                  .registerCustomer(regType)
                                  .then((status) async {
                                if (status.isSuccess) {
                                  Get.toNamed(
                                    RouteHelper
                                        .getCustomerRegFirstStepCompleteRoute(
                                      regType,
                                    ),
                                  );
                                } else {
                                  Get.toNamed(
                                    RouteHelper.getTechnicalErrorRoute(
                                      'customer_reg_first_step_failed_msg'.tr,
                                      'please_try_again'.tr,
                                      AppConstants.FROM_CUSTOMER_REG_PAPER_KYC,
                                    ),
                                  );
                                }
                              });
                            } else {
                              Get.toNamed(
                                RouteHelper.getCustomerRegPinInputRoute(),
                              );
                            }
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            body: WillPopScope(
              onWillPop: () async {
                onBackPress();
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
                              keyboardType: TextInputType.name,
                              onChange: (value) {
                                onboardController.name = value;
                              },
                            ),
                            SizedBox(
                              height: 15,
                            ),
                            ShadowedDropDownField(
                              value: onboardController.gender,
                              list: onboardController.getGenderList(),
                              hintText: 'gender'.tr,
                              keyboardType: TextInputType.name,
                              onChange: (value) {
                                onboardController.gender = value;
                              },
                            ),
                            isPaperKyc(regType)
                                ? SizedBox(
                                    height: 15,
                                  )
                                : SizedBox.shrink(),
                            isPaperKyc(regType)
                                ? ShadowedTextField(
                                    hintText: 'nid_number'.tr,
                                    keyboardType: TextInputType.name,
                                    onChange: (value) {
                                      onboardController.nid = value;
                                    },
                                  )
                                : SizedBox.shrink(),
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

  bool isPaperKyc(String regType) {
    if (regType == AppConstants.REG_PAPER_KYC)
      return true;
    else
      return false;
  }

  onBackPress() {
    Get.close(2);
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/customer_onboarding_controller.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/confirm_dialog.dart';
import 'package:mfs_agent/view/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/commonComponents/custom_snackbar.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/commonComponents/shadowed_text_field.dart';

class CustomerRegMobileNumberInputScreen extends StatelessWidget {
  final String regType;

  const CustomerRegMobileNumberInputScreen(this.regType, {Key key})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<CustomerOnboardingController>(
        builder: (onboardController) {
          return Scaffold(
            resizeToAvoidBottomInset: false,
            bottomNavigationBar: BottomWidget(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                      bottom: SizeConfig.screenHeight * FooterTextPadding),
                  child: !onboardController.isLoading
                      ? FooterButton(
                          title: 'next_step'.tr,
                          onPress: () {
                            if (onboardController.isMobileNumberValid()) {
                              onboardController
                                  .checkUserStatus(
                                      onboardController
                                          .customerMobileNumber.value,
                                      "")
                                  .then((status) async {
                                if (status.isSuccess) {
                                  if (onboardController.isExistingUser)
                                    Get.dialog(ConfirmDialog(
                                      text: 'number_already_used_message'.tr,
                                    ));
                                  else
                                    Get.toNamed(
                                      RouteHelper
                                          .getCustomerRegOperatorSelectionRoute(
                                        regType,
                                      ),
                                    );
                                } else {
                                  showCustomSnackBar(status.message);
                                }
                              });
                            }
                          },
                        )
                      : Center(child: CircularProgressIndicator()),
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
                    'enter_customer_wallet_number'.tr,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w300),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  FormBuilder(
                    autovalidateMode: AutovalidateMode.always,
                    child: ShadowedTextField(
                      ctrl: onboardController.customerMobileNumberController,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                        LengthLimitingTextInputFormatter(11),
                      ],
                      validator: (value) {
                        if (value == null || value.trim() == "")
                          return "required".tr;
                        else if (value.length != 11)
                          return "invalid_phone_message".tr;
                        else
                          return null;
                      },
                      hintText: 'mobile_number'.tr,
                      onChange: (text) {
                        onboardController.customerMobileNumber.value = text;
                      },
                    ),
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  // Obx(
                  //   () => onboardController.shouldShowError.value
                  //       ? Text(
                  //           onboardController.mobileNumberValidationError.value,
                  //           style: TextStyle(
                  //               color: ErrorColor,
                  //               fontWeight: FontWeight.w300,
                  //               fontSize: 16),
                  //         )
                  //       : SizedBox(height: 10),
                  // ),
                ],
              ),
            )),
          );
        },
      ),
    );
  }
}

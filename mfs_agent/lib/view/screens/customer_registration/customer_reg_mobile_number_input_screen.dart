import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/customer_onboarding_controller.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/util/app_enums.dart';
import 'package:mfs_agent/view/commonComponents/common_appbar.dart';
import 'package:mfs_agent/view/commonComponents/confirm_dialog.dart';
import 'package:mfs_agent/view/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/commonComponents/custom_snackbar.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/commonComponents/shadowed_text_field.dart';
import 'package:mfs_agent/view/screens/customer_registration/customer_reg_operator_bottomsheet.dart';

class CustomerRegMobileNumberInputScreen extends StatelessWidget {
  final String regType;

  CustomerRegMobileNumberInputScreen(this.regType, {Key key}) : super(key: key);

  bool isError = false;

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<CustomerOnboardingController>(
        builder: (onboardController) {
          return Scaffold(
            resizeToAvoidBottomInset: true,
            appBar: CommonAppBar(
              text: 'customer_reg'.tr,
            ),
            // bottomNavigationBar: BottomWidget(
            //   children: [
            //     Padding(
            //       padding: EdgeInsets.only(
            //           bottom: SizeConfig.screenHeight * FooterTextPadding),
            //       child: !onboardController.isLoading
            //           ? FooterButton(
            //               title: 'next'.tr,
            //               onPress: () {
            //                 if (onboardController.isMobileNumberValid()) {
            //                   onboardController
            //                       .checkUserStatus(
            //                           onboardController
            //                               .customerMobileNumber.value,
            //                           "")
            //                       .then((status) async {
            //                     if (status.isSuccess) {
            //                       if (onboardController.isExistingUser)
            //                         Get.dialog(ConfirmDialog(
            //                           text: 'number_already_used_message'.tr,
            //                         ));
            //                       else
            //                         Get.toNamed(
            //                           RouteHelper
            //                               .getCustomerRegOperatorSelectionRoute(
            //                             regType,
            //                           ),
            //                         );
            //                     } else {
            //                       showCustomSnackBar(status.message);
            //                     }
            //                   });
            //                 }
            //               },
            //             )
            //           : Center(child: CircularProgressIndicator()),
            //     ),
            //   ],
            // ),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                     /* Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          CustomIconButton(
                            icon: Icons.arrow_back,
                            onPressed: () {
                              Get.back();
                            },
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 20,
                      ),*/
                      Text(
                        'enter_customer_wallet_number'.tr,
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w300),
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      FormBuilder(
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        child: ShadowedTextField(
                          maxLength: 11,
                          ctrl:
                              onboardController.customerMobileNumberController,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                          ],
                          isError: isError,
                          validator: (value) {
                            if (value.length >= 11 &&
                                !AppConstants.BD_PHONE_REGEX.hasMatch(value)) {
                              isError = true;
                              return "mobile_number_error_msg".tr;
                            } else {
                              isError = false;
                              return null;
                            }
                          },
                          autofocus: false,
                          hintText: 'mobile_number_hint'.tr,
                          keyboardType: TextInputType.number,
                          onChange: (text) {
                            onboardController.customerMobileNumber.value = text;

                            if (text.length == 11)
                              FocusScope.of(context)
                                  .requestFocus(new FocusNode());
                          },
                        ),
                      ),
                      SizedBox(
                        height: 15,
                      ),
                    ],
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
                  Padding(
                    padding: EdgeInsets.only(
                        bottom: SizeConfig.screenHeight * FooterTextPadding),
                    child: !onboardController.isLoading
                        ? FooterButton(
                            title: 'next'.tr,
                            onPress: onboardController
                                        .customerMobileNumber.value.length ==
                                    11
                                ? () {
                                    if (onboardController
                                        .isMobileNumberValid()) {
                                      onboardController.checkUserStatus().then(
                                        (status) async {
                                          if (status.isSuccess) {
                                            switch (onboardController
                                                .customerFlag) {
                                              case CustomerStatus
                                                  .ExistingWithKyc:
                                                Get.dialog(
                                                  ConfirmDialog(
                                                    text:
                                                        'number_already_used_message'
                                                            .tr,
                                                  ),
                                                );
                                                break;
                                              case CustomerStatus
                                                  .ExistingWithoutKyc:
                                                //todo show the bottomsheet
                                              showOperatorSelectorForCustomerOnboarding();

                                                /*Get.toNamed(
                                                  RouteHelper
                                                      .getCustomerRegOperatorSelectionRoute(
                                                    regType,
                                                  ),
                                                );*/
                                                break;
                                              case CustomerStatus.NewUser:
                                              //todo show the bottomsheet
                                                showOperatorSelectorForCustomerOnboarding();
                                                /*Get.toNamed(
                                                  RouteHelper
                                                      .getCustomerRegOperatorSelectionRoute(
                                                    regType,
                                                  ),
                                                );*/
                                                break;
                                              case CustomerStatus.Default:
                                                showCustomSnackBar(
                                                  'something_went_wrong'.tr,
                                                  isError: true,
                                                );
                                                break;
                                            }
                                          } else {
                                            showCustomSnackBar(
                                              status.message,
                                              isError: true,
                                            );
                                          }
                                        },
                                      );
                                    }
                                  }
                                : null,
                          )
                        : Center(child: CircularProgressIndicator()),
                  ),
                ],
              ),
            )),
          );
        },
      ),
    );
  }
}

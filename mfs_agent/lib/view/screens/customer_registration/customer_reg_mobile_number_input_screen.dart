import 'package:agentapp/controller/customer_onboarding_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/app_enums.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/confirm_dialog.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:agentapp/view/commonComponents/shadowed_text_field.dart';
import 'package:agentapp/view/screens/customer_registration/operator_selector_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';

class CustomerRegMobileNumberInputScreen extends StatefulWidget {
  const CustomerRegMobileNumberInputScreen({super.key});

  @override
  CustomerRegMobileNumberInputScreenState createState() =>
      CustomerRegMobileNumberInputScreenState();
}

class CustomerRegMobileNumberInputScreenState
    extends State<CustomerRegMobileNumberInputScreen> {
  bool isError = false;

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
              actionButtons: [],
            ),
            body: Padding(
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
                      Text(
                        'enter_customer_wallet_number'.tr,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                      SizedBox(height: 20),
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

                            if (text.length == 11) {
                              FocusScope.of(context).requestFocus(FocusNode());
                            }
                          },
                        ),
                      ),
                      SizedBox(height: 15),
                    ],
                  ),
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: SizeConfig.screenHeight! * FooterTextPadding,
                    ),
                    child: !onboardController.isLoading
                        ? FooterButton(
                            title: 'next'.tr,
                            onPress: onboardController.isMobileNumberValid()
                                ? () {
                                    onboardController.checkUserStatus().then((
                                      status,
                                    ) async {
                                      if (status.isSuccess) {
                                        switch (onboardController
                                            .customerFlag) {
                                          case CustomerStatus.ExistingWithKyc:
                                            Get.dialog(
                                              ConfirmDialog(
                                                text:
                                                    'number_already_used_message'
                                                        .tr,
                                              ),
                                            );
                                            break;
                                          case CustomerStatus.InvalidUserType:
                                            Get.dialog(
                                              ConfirmDialog(
                                                text:
                                                    'customer_registration_invalid_number'
                                                        .tr,
                                              ),
                                            );
                                            break;
                                          case CustomerStatus
                                              .ExistingWithoutKyc:
                                            showMessageDialog(
                                              isError: false,
                                              isDismissible: true,
                                              bodyContent: Text(
                                                'customer_registered_without_ekyc'
                                                    .tr,
                                                textAlign: TextAlign.center,
                                              ),
                                              footerContent: Text(
                                                'proceed'.tr,
                                                style: TextStyle(
                                                  fontSize: Dimensions
                                                      .FONT_SIZE_LARGE,
                                                  color: BtnTextColor,
                                                ),
                                              ),
                                              footerBgColor: PrimaryColor,
                                              bodyIcon:
                                                  "assets/icons/ic_alert.svg",
                                              footerWidgetOnTap: () => {
                                                showOperatorSelectorBottomSheet(
                                                  null,
                                                  onboardController,
                                                ),
                                              },
                                            );
                                            break;
                                          case CustomerStatus.NewUser:
                                            showOperatorSelectorBottomSheet(
                                              null,
                                              onboardController,
                                            );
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
                                    });
                                  }
                                : null,
                          )
                        : Center(child: CircularProgressIndicator()),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

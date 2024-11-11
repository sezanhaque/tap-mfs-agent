import 'package:agentapp/controller/user_status_controller.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:agentapp/view/commonComponents/shadowed_text_field.dart';
import 'package:agentapp/view/screens/customer_registration/operator_selector_bottomsheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';

class UserStatusMobileNumberInputScreen extends StatelessWidget {
  UserStatusMobileNumberInputScreen({Key? key}) : super(key: key);

  bool isError = false;
  bool isSimReady = false;

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: Container(
          child: GetBuilder<UserStatusController>(
              initState: (_) async {},
              builder: (userStatusController) {
                return Padding(
                  padding: EdgeInsets.only(
                    left: AppLeftPadding,
                    right: AppRightPadding,
                    top: 20,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 20,
                          ),
                          Text(
                            'enter_your_mobile_number'.tr,
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w300),
                          ),
                          SizedBox(
                            height: 20,
                          ),
                          FormBuilder(
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            child: ShadowedTextField(
                              maxLength: 11,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'[0-9]')),
                              ],
                              isError: isError,
                              validator: (value) {
                                if (value.length >= 11 &&
                                    !AppConstants.BD_PHONE_REGEX
                                        .hasMatch(value)) {
                                  isError = true;
                                  return "mobile_number_error_msg".tr;
                                }
                                else {
                                  isError = false;
                                  return null;
                                }
                              },
                              autofocus: false,
                              hintText: 'mobile_number_hint'.tr,
                              keyboardType: TextInputType.number,
                              onChange: (text) {
                                userStatusController.mobileNumber.value = text;

                                if (text.length == 11)
                                  FocusScope.of(context)
                                      .requestFocus(new FocusNode());
                              },
                              ctrl: userStatusController.mobileNumberController,
                            ),
                          ),
                          SizedBox(
                            height: 15,
                          ),
                        ],
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                            bottom:
                                SizeConfig.screenHeight! * FooterTextPadding),
                        child: !userStatusController.isLoading
                            ? FooterButton(
                                title: 'next'.tr,
                                onPress:
                                    userStatusController.isMobileNumberValid()
                                        ? () {
                                            userStatusController
                                                .checkUserStatus()
                                                .then(
                                              (checkUser) async {
                                                if (checkUser!.doesUserExist !=
                                                        null &&
                                                    checkUser.doesUserExist !=
                                                        false) {
                                                  showOperatorSelectorBottomSheet(
                                                    userStatusController,
                                                    null,
                                                  );
                                                } else {
                                                  showCustomSnackBar(
                                                      checkUser.message);
                                                }
                                              },
                                            );
                                          }
                                        : null,
                              )
                            : Center(child: CircularProgressIndicator()),
                      ),
                    ],
                  ),
                );
              }),
        ),
      ),
    );
  }
}

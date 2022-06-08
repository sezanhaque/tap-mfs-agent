import 'package:agentapp/controller/user_status_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/confirm_dialog.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:agentapp/view/commonComponents/shadowed_text_field.dart';
import 'package:agentapp/view/screens/customer_registration/operator_selector_bottomsheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';
import 'package:mobile_number/mobile_number.dart';
import 'package:telephony/telephony.dart';

class UserStatusMobileNumberInputScreen extends StatelessWidget {
  UserStatusMobileNumberInputScreen({Key key}) : super(key: key);
  final telephony = Telephony.instance;

  bool isError = false;
  bool isSimReady = false;

  Future<bool> _initPermissions() async {
    var hasPhonePermission = await MobileNumber.hasPhonePermission;
    if (hasPhonePermission) {
      return true;
    } else {
      await MobileNumber.requestPhonePermission;
      var isPermissionGranted = await MobileNumber.hasPhonePermission;
      return isPermissionGranted;
    }
  }

  void showModalErrorMessage(message) {
    showMessageDialog(
        isError: true,
        bodyContent: Text(message, textAlign: TextAlign.center),
        footerContent: Text(
          'try_again'.tr,
          style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
        ),
        onClose: () {
          onModalEscape();
        },
        footerBgColor: ErrorColor,
        footerWidgetOnTap: () {
          onModalEscape();
        });
  }

  Future<bool> onModalEscape() async {
    bool isCurrentSimReady = (await telephony.simState) == SimState.READY;
    if (isCurrentSimReady) Get.back();
    return false;
  }

  Future<bool> checkSimState() async {
    bool isCurrentSimReady = (await telephony.simState) == SimState.READY;
    return isCurrentSimReady;
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: Container(
          child: GetBuilder<UserStatusController>(initState: (_) async {
            if (!await checkSimState()) {
              showModalErrorMessage("Sim not present or ready!");
            }
          }, builder: (userStatusController) {
            return Padding(
              padding: EdgeInsets.only(
                left: AppLeftPadding,
                right: AppRightPadding,
                top: 20,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    //mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // CustomIconButton(
                      //   icon: Icons.arrow_back,
                      //   onPressed: () {
                      //     /// If we use Get.back() then user number input screen won't goto 5 sec later from splash screen
                      //     // Get.back();
                      //     /// But if we use Get.toNamed then it will work
                      //     Get.toNamed(RouteHelper.getSplashRoute());
                      //   },
                      // ),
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
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        child: ShadowedTextField(
                          maxLength: 11,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                          ],
                          isError: isError,
                          validator: (value) {
                            // if (value == null || value.trim() == "")
                            //   return "required".tr;
                            // else if (value.length != 11)
                            //   return "invalid_phone_message".tr;
                            // else if (!AppConstants.BD_PHONE_REGEX
                            //     .hasMatch(value))
                            //   return "invalid_phone_message".tr;

                            if (value.length >= 11 &&
                                !AppConstants.BD_PHONE_REGEX.hasMatch(value)) {
                              isError = true;
                              return "mobile_number_error_msg".tr;
                            }

                            // else if (!AppConstants.BD_PHONE_REGEX
                            //     .hasMatch(value))
                            //   return "invalid_phone_message".tr;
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

                  // Obx(
                  //   () => userStatusController.shouldShowError.value
                  //       ? Text(
                  //           userStatusController
                  //               .mobileNumberValidationError.value,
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
                    child: !userStatusController.isLoading
                        ? FooterButton(
                            title: 'next'.tr,
                            onPress: userStatusController.isMobileNumberValid()
                                ? () async {
                                    var isPermitted = await _initPermissions();
                                    if (isPermitted)
                                      userStatusController
                                          .checkUserStatus()
                                          .then(
                                        (status) async {
                                          if (status.isSuccess) {
                                            if (userStatusController
                                                .shouldGoToRegistration)
                                              Get.dialog(
                                                ConfirmDialog(
                                                    text:
                                                        'Agent not registered!'),
                                              );
                                            //todo remove the line below in the future builds
                                            //Get.toNamed(RouteHelper.getPinInputForRegRoute());
                                            else {
                                              showOperatorSelectorBottomSheet(
                                                userStatusController,
                                                null,
                                              );
                                            }
                                          } else {
                                            showCustomSnackBar(status.message);
                                          }
                                        },
                                      );
                                    else {}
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

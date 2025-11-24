import 'package:agentapp/controller/auth_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/styles.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/custom_button.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class VerificationScreen extends StatelessWidget {
  final String number;

  const VerificationScreen({super.key, required this.number});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'phone_verification'.tr),
      body: SafeArea(
        child: Center(
          child: Scrollbar(
            child: SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              padding: EdgeInsets.all(Dimensions.PADDING_SIZE_SMALL),
              child: Center(
                child: SizedBox(
                  width: 1170,
                  child: GetBuilder<AuthController>(
                    builder: (authController) {
                      return Column(
                        children: [
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: 'enter_the_verification_sent_to'.tr,
                                  style: robotoRegular.copyWith(
                                    color: Theme.of(context).disabledColor,
                                  ),
                                ),
                                TextSpan(
                                  text: ' $number',
                                  style: robotoMedium.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).textTheme.bodyLarge!.color,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 39,
                              vertical: 35,
                            ),
                            child: PinCodeTextField(
                              appContext: context,
                              length: 4,
                              // obscureText: signinController.obscurePin.value,
                              animationType: AnimationType.fade,
                              pinTheme: PinTheme(
                                shape: PinCodeFieldShape.box,
                                borderRadius: BorderRadius.circular(5),
                                fieldHeight: SizeConfig.screenHeight! * 0.07,
                                fieldWidth:
                                    (SizeConfig.screenWidth! - (40 + 120)) / 4,
                                activeColor: Colors.grey.withValues(alpha: .5),
                                selectedColor: PrimaryColor,
                                inactiveColor: Colors.grey.withValues(
                                  alpha: .5,
                                ),
                                inactiveFillColor: Colors.white,
                                activeFillColor: Colors.white,
                                selectedFillColor: Colors.white,
                              ),
                              animationDuration: Duration(milliseconds: 300),
                              backgroundColor: Colors.white,
                              enableActiveFill: true,

                              keyboardType: TextInputType.number,
                              boxShadows: [ShadowMedium],
                              onChanged: authController.updateVerificationCode,
                              beforeTextPaste: (text) => true,
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'did_not_receive_the_code'.tr,
                                style: robotoRegular.copyWith(
                                  color: Theme.of(context).disabledColor,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  authController.forgetPassword(number).then((
                                    value,
                                  ) {
                                    if (value.isSuccess) {
                                      showCustomSnackBar(
                                        'resent_code_successful'.tr,
                                        isError: false,
                                      );
                                    } else {
                                      showCustomSnackBar(value.message);
                                    }
                                  });
                                },
                                child: Text('resent_it'.tr),
                              ),
                            ],
                          ),
                          authController.verificationCode.length == 4
                              ? !authController.isLoading
                                    ? CustomButton(
                                        buttonText: 'verify'.tr,
                                        onPressed: () {
                                          authController.verifyToken(number).then((
                                            value,
                                          ) {
                                            if (value.isSuccess) {
                                              //Get.toNamed(RouteHelper.getResetPasswordRoute(number, authController.verificationCode, 'reset-password'));
                                            } else {
                                              showCustomSnackBar(value.message);
                                            }
                                          });
                                        },
                                      )
                                    : Center(child: CircularProgressIndicator())
                              : SizedBox.shrink(),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

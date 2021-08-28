import 'package:mfs_agent/controller/auth_controller.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/util/dimensions.dart';
import 'package:mfs_agent/util/styles.dart';
import 'package:mfs_agent/view/base/custom_app_bar.dart';
import 'package:mfs_agent/view/base/custom_button.dart';
import 'package:mfs_agent/view/base/custom_snackbar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class VerificationScreen extends StatelessWidget {
  final String number;
  VerificationScreen({@required this.number});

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
                child: GetBuilder<AuthController>(builder: (authController) {
                  return Column(children: [
                    RichText(
                        text: TextSpan(children: [
                      TextSpan(
                          text: 'enter_the_verification_sent_to'.tr,
                          style: robotoRegular.copyWith(
                              color: Theme.of(context).disabledColor)),
                      TextSpan(
                          text: ' $number',
                          style: robotoMedium.copyWith(
                              color:
                                  Theme.of(context).textTheme.bodyText1.color)),
                    ])),
                    Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 39, vertical: 35),
                      child: PinCodeTextField(
                        length: 4,
                        appContext: context,
                        keyboardType: TextInputType.number,
                        animationType: AnimationType.slide,
                        pinTheme: PinTheme(
                          shape: PinCodeFieldShape.box,
                          fieldHeight: 60,
                          fieldWidth: 60,
                          borderWidth: 1,
                          borderRadius: BorderRadius.circular(10),
                          selectedColor:
                              Theme.of(context).primaryColor.withOpacity(0.2),
                          selectedFillColor: Colors.white,
                          inactiveFillColor:
                              Theme.of(context).disabledColor.withOpacity(0.2),
                          inactiveColor:
                              Theme.of(context).primaryColor.withOpacity(0.2),
                          activeColor:
                              Theme.of(context).primaryColor.withOpacity(0.4),
                          activeFillColor:
                              Theme.of(context).disabledColor.withOpacity(0.2),
                        ),
                        animationDuration: Duration(milliseconds: 300),
                        backgroundColor: Colors.transparent,
                        enableActiveFill: true,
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
                                color: Theme.of(context).disabledColor),
                          ),
                          TextButton(
                            onPressed: () {
                              authController
                                  .forgetPassword(number)
                                  .then((value) {
                                if (value.isSuccess) {
                                  showCustomSnackBar(
                                      'resent_code_successful'.tr,
                                      isError: false);
                                } else {
                                  showCustomSnackBar(value.message);
                                }
                              });
                            },
                            child: Text('resent_it'.tr),
                          ),
                        ]),
                    authController.verificationCode.length == 4
                        ? !authController.isLoading
                            ? CustomButton(
                                buttonText: 'verify'.tr,
                                onPressed: () {
                                  authController
                                      .verifyToken(number)
                                      .then((value) {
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
                  ]);
                }))),
      )))),
    );
  }
}

import 'package:agentapp/controller/auth_controller.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/util/styles.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/custom_button.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/commonComponents/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgetPassScreen extends StatelessWidget {
  final TextEditingController _numberController = TextEditingController();

  ForgetPassScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'forgot_password'.tr),
      body: SafeArea(
        child: Center(
          child: Scrollbar(
            child: SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              padding: EdgeInsets.all(Dimensions.PADDING_SIZE_SMALL),
              child: Center(
                child: SizedBox(
                  width: 1170,
                  child: Column(
                    children: [
                      Text(
                        'please_enter_mobile'.tr,
                        style: robotoRegular,
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 50),
                      CustomTextField(
                        controller: _numberController,
                        inputType: TextInputType.phone,
                        inputAction: TextInputAction.done,
                        hintText: 'phone'.tr,
                        prefixIcon: ImageConstants.call,
                        onSubmit: (text) =>
                            GetPlatform.isWeb ? _forgetPass() : null,
                      ),
                      SizedBox(height: Dimensions.PADDING_SIZE_LARGE),
                      GetBuilder<AuthController>(
                        builder: (authController) {
                          return !authController.isLoading
                              ? CustomButton(
                                  buttonText: 'next'.tr,
                                  onPressed: () => _forgetPass(),
                                )
                              : Center(child: CircularProgressIndicator());
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _forgetPass() {
    String phone = _numberController.text.trim();
    if (phone.isEmpty) {
      showCustomSnackBar('enter_phone_number'.tr);
    } else if (phone.length < 6) {
      showCustomSnackBar('enter_a_valid_phone_number'.tr);
    } else {
      Get.find<AuthController>().forgetPassword(phone).then((status) async {
        if (status.isSuccess) {
          //Get.toNamed(RouteHelper.getVerificationRoute(_phone));
        } else {
          showCustomSnackBar(status.message);
        }
      });
    }
  }
}

import 'package:agentapp/controller/add_money_controller.dart';
import 'package:agentapp/controller/otp_controller.dart';
import 'package:agentapp/controller/user_status_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/view/commonComponents/custom_icon_button.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

// TEMP: Show API response in a dialog for debugging
void showApiResponseDialog(BuildContext context, String title, dynamic response) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Text(response?.toString() ?? 'No response'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text('Close'),
        ),
      ],
    ),
  );
}

class TrnsAddMoneyOtpScreen extends StatelessWidget {
  final OtpController otpController = Get.put(OtpController());
  final AddMoneyController addMoneyController = Get.find<AddMoneyController>();

  TrnsAddMoneyOtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<UserStatusController>(
        builder: (userStatusController) {
          return Scaffold(
            resizeToAvoidBottomInset: true,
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
                      CustomIconButton(
                        icon: Icons.arrow_back,
                        onPressed: () {
                          Get.back();
                        },
                      ),
                      SizedBox(height: 20),
                      Text(
                        'input_otp_message'.tr,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                      SizedBox(height: 32),
                      PinCodeTextField(
                        appContext: context,
                        length: 6,
                        controller: otpController.otpTextController,
                        keyboardType: TextInputType.number,
                        animationType: AnimationType.fade,
                        pinTheme: PinTheme(
                          shape: PinCodeFieldShape.box,
                          borderRadius: BorderRadius.circular(10),
                          fieldHeight: 55,
                          fieldWidth: 45,
                          activeColor: Colors.grey.withAlpha((0.5 * 255).toInt()),
                          selectedColor: PrimaryColor,
                          inactiveColor: Colors.grey.withAlpha((0.5 * 255).toInt()),
                          disabledColor: Colors.grey.withAlpha((0.2 * 255).toInt()),
                          inactiveFillColor: Colors.white,
                          activeFillColor: Colors.white,
                          selectedFillColor: Colors.white,
                        ),
                        animationDuration: Duration(milliseconds: 300),
                        backgroundColor: Colors.white,
                        enableActiveFill: true,
                        enablePinAutofill: true,
                        onChanged: (value) {
                          userStatusController.otp.value = value;
                          otpController.otpTextController.text = value;
                        },
                        onCompleted: (v) {
                          userStatusController.otp.value = v;
                          otpController.otpTextController.text = v;
                        },
                        beforeTextPaste: (text) {
                          return false;
                        },
                      ),
                      SizedBox(height: 35),
                      Obx(
                        () => Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              otpController.getRemainingTime(),
                              style: TextStyle(fontSize: 16),
                            ),
                            SizedBox(width: 8),
                            otpController.remainingTime.value > 0
                                ? SizedBox(
                                    height: 14,
                                    width: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(PrimaryColor),
                                    ),
                                  )
                                : SizedBox(),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Obx(
                    () => Padding(
                      padding: EdgeInsets.only(
                        bottom: SizeConfig.screenHeight! * FooterTextPadding,
                      ),
                      child: otpController.isLoading.value
                          ? Center(child: CircularProgressIndicator())
                          : FooterButton(
                              title: 'Submit',
                              onPress: otpController.otpTextController.text.length == 6 && !addMoneyController.isLoading
                                  ? () async {
                                      addMoneyController.otpTextController.text = otpController.otpTextController.text;
                                      final response = await addMoneyController.completeAddMoney();
                                      showApiResponseDialog(context, 'Add Money Complete Response', response.body);
                                      if (response.statusCode == 200) {
                                        final args = {
                                          'accountHolderName': addMoneyController.accountHolderName,
                                          'accountNumber': addMoneyController.accountNumber,
                                          'amount': addMoneyController.amount,
                                          'fee': addMoneyController.transactionFee,
                                          'newBalance': 0.0, // Optionally update with real balance if available
                                          'transactionId': addMoneyController.transactionId,
                                          'dateTime': DateTime.now().toString(),
                                        };
                                        Get.offAllNamed(RouteHelper.getAddMoneySuccessScreen(), arguments: args);
                                      } else {
                                        Get.snackbar(
                                          'Error',
                                          addMoneyController.errorMessage.isNotEmpty ? addMoneyController.errorMessage : 'Transaction failed',
                                          backgroundColor: Colors.red[100],
                                          colorText: Colors.red[900],
                                        );
                                      }
                                    }
                                  : null,
                            ),
                    ),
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

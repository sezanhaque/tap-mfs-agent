import 'package:agentapp/controller/add_money_controller.dart';
import 'package:agentapp/controller/add_money_otp_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/view/commonComponents/custom_icon_button.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class TrnsAddMoneyOtpScreen extends StatefulWidget {
  const TrnsAddMoneyOtpScreen({super.key});

  @override
  State<TrnsAddMoneyOtpScreen> createState() => _TrnsAddMoneyOtpScreenState();
}

class _TrnsAddMoneyOtpScreenState extends State<TrnsAddMoneyOtpScreen> {
  late final AddMoneyController addMoneyController;
  late final AddMoneyOtpController otpController;

  @override
  void initState() {
    super.initState();
    addMoneyController = Get.find<AddMoneyController>();
    otpController = Get.find<AddMoneyOtpController>();
  }

  @override
  void dispose() {
    // addMoneyController.otpTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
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
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w300),
                ),
                SizedBox(height: 32),
                PinCodeTextField(
                  appContext: context,
                  length: 6,
                  controller: addMoneyController.otpTextController,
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
                    addMoneyController.otp.value = value;
                  },
                  onCompleted: (v) {
                    addMoneyController.otp.value = v;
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
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  PrimaryColor,
                                ),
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
                child: addMoneyController.isButtonLoading.value
                    ? Center(child: CircularProgressIndicator())
                    : FooterButton(
                        title: 'Submit',
                        onPress: addMoneyController.validateOtp()
                            ? () => addMoneyController.onOTPSubmit()
                            : null,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

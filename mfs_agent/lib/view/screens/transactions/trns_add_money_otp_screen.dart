import 'package:agentapp/controller/trns_add_money_otp_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class TrnsAddMoneyOtpScreen extends StatelessWidget {
  const TrnsAddMoneyOtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TrnsAddMoneyOtpController controller = Get.put(TrnsAddMoneyOtpController());
    
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: CustomAppBar(
        title: 'add_money'.tr,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: Dimensions.PADDING_SIZE_LARGE),
                    
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: PrimaryColor.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.phone_android,
                        size: 40,
                        color: PrimaryColor,
                      ),
                    ),
                    
                    SizedBox(height: Dimensions.PADDING_SIZE_LARGE),
                    
                    Text(
                      'Enter Verification Code',
                      style: TextStyle(
                        fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    
                    SizedBox(height: Dimensions.PADDING_SIZE_SMALL),
                    
                    Text(
                      'We have sent a 6-digit OTP to your\nregistered mobile number',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                        color: Colors.grey[600],
                      ),
                    ),
                    
                    SizedBox(height: Dimensions.PADDING_SIZE_EXTRA_LARGE),
                    
                    PinCodeTextField(
                      appContext: context,
                      length: 6,
                      controller: controller.otpTextController,
                      keyboardType: TextInputType.number,
                      animationType: AnimationType.fade,
                      pinTheme: PinTheme(
                        shape: PinCodeFieldShape.box,
                        borderRadius: BorderRadius.circular(10),
                        fieldHeight: 55,
                        fieldWidth: 45,
                        activeColor: PrimaryColor,
                        selectedColor: PrimaryColor,
                        inactiveColor: Colors.grey[300]!,
                        activeFillColor: Colors.white,
                        selectedFillColor: Colors.white,
                        inactiveFillColor: Colors.white,
                      ),
                      animationDuration: Duration(milliseconds: 300),
                      backgroundColor: Colors.transparent,
                      enableActiveFill: true,
                      onCompleted: (value) {
                        controller.onOtpChanged(value);
                      },
                      onChanged: (value) {
                        controller.onOtpChanged(value);
                      },
                    ),
                    
                    SizedBox(height: Dimensions.PADDING_SIZE_LARGE),
                    
                    Obx(() => Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (controller.remainingTime.value > 0) ...[
                          Icon(
                            Icons.access_time,
                            size: 18,
                            color: Colors.grey[600],
                          ),
                          SizedBox(width: 8),
                          Text(
                            controller.getRemainingTime(),
                            style: TextStyle(
                              fontSize: Dimensions.FONT_SIZE_DEFAULT,
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ] else ...[
                          TextButton(
                            onPressed: controller.onResendOtp,
                            child: Text(
                              'Resend OTP',
                              style: TextStyle(
                                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                color: PrimaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    )),
                    
                    SizedBox(height: Dimensions.PADDING_SIZE_EXTRA_LARGE),
                    
                    Container(
                      padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10.0),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withValues(alpha: 0.1),
                            spreadRadius: 1,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Transaction Details',
                            style: TextStyle(
                              fontSize: Dimensions.FONT_SIZE_DEFAULT,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
                          _buildDetailRow('Bank', 'Trust Bank'),
                          SizedBox(height: 8),
                          _buildDetailRow('Account Number', controller.accountNumber),
                          SizedBox(height: 8),
                          _buildDetailRow('Amount', '${controller.totalAmount.toStringAsFixed(2)} BDT'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          Container(
            padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.2),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: Obx(() => SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: (controller.isButtonEnabled.value && !controller.isLoading.value) 
                    ? controller.onSubmitOtp
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: PrimaryColor,
                  disabledBackgroundColor: Colors.grey[300],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  elevation: 0,
                ),
                child: controller.isLoading.value
                    ? SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        'Submit',
                        style: TextStyle(
                          fontSize: Dimensions.FONT_SIZE_DEFAULT,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
              ),
            )),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: Dimensions.FONT_SIZE_SMALL,
            color: Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: Dimensions.FONT_SIZE_SMALL,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

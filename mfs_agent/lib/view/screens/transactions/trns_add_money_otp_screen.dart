import 'dart:async';
import 'package:agentapp/controller/add_money_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/screens/transactions/trns_add_money_success_screen.dart';
import 'package:agentapp/models/tbl_add_money_complete_response.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class TrnsAddMoneyOtpScreen extends StatefulWidget {
  const TrnsAddMoneyOtpScreen({super.key});

  @override
  State<TrnsAddMoneyOtpScreen> createState() => _TrnsAddMoneyOtpScreenState();
}

class _TrnsAddMoneyOtpScreenState extends State<TrnsAddMoneyOtpScreen> {
  int _remainingTime = 120;
  bool _isButtonEnabled = false;
  bool _isLoading = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _remainingTime = 120;
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingTime > 0) {
        setState(() {
          _remainingTime--;
        });
      } else {
        timer.cancel();
        _showOtpExpiredDialog();
      }
    });
  }

  void _showOtpExpiredDialog() {
    Get.dialog(
      AlertDialog(
        title: Text('OTP Expired'),
        content: Text('Your OTP has expired. Please request a new one.'),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              Get.back();
            },
            child: Text('OK', style: TextStyle(color: PrimaryColor)),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  String _getRemainingTime() {
    int minutes = _remainingTime ~/ 60;
    int seconds = _remainingTime % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _onResendOtp() async {
    final controller = Get.find<AddMoneyController>();
    
    _timer?.cancel();
    controller.otpTextController.clear();
    setState(() {
      _isButtonEnabled = false;
    });
    
    try {
      await controller.resendOtp();
      _startTimer();
      
      Get.snackbar(
        'OTP Sent',
        'A new OTP has been sent to your registered mobile number',
        backgroundColor: Colors.green[100],
        colorText: Colors.green[900],
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to resend OTP. Please try again.',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
    }
  }

  void _onOtpChanged(String value) {
    setState(() {
      _isButtonEnabled = value.length == 6;
    });
  }

  Future<void> _onSubmitOtp() async {
    final controller = Get.find<AddMoneyController>();
    final otpText = controller.otpTextController.text;
    
    if (otpText.length != 6) {
      Get.snackbar(
        'Error',
        'Please enter 6-digit OTP',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await controller.completeAddMoney();

      if (response.statusCode == 200) {
        final completeResponse = TBLAddMoneyCompleteResponse.fromJson(response.body);
        _timer?.cancel();
        setState(() {
          _isLoading = false;
        });
        
        Get.off(
          () => TrnsAddMoneySuccessScreen(),
          arguments: {
            'accountNumber': controller.accountNumber,
            'accountHolderName': controller.accountHolderName,
            'amount': controller.amount,
            'transactionFee': controller.transactionFee,
            'totalAmount': controller.totalAmount,
            'transactionId': controller.transactionId,
            'message': completeResponse.message,
            'bankName': 'Trust Bank',
          },
        );
      } else {
        setState(() {
          _isLoading = false;
        });
        Get.snackbar(
          'Error',
          controller.errorMessage,
          backgroundColor: Colors.red[100],
          colorText: Colors.red[900],
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      Get.snackbar(
        'Error',
        'Failed to connect to server. Please try again.',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AddMoneyController>(
      builder: (controller) {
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
                          onCompleted: _onOtpChanged,
                          onChanged: _onOtpChanged,
                        ),
                        SizedBox(height: Dimensions.PADDING_SIZE_LARGE),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (_remainingTime > 0) ...[
                              Icon(
                                Icons.access_time,
                                size: 18,
                                color: Colors.grey[600],
                              ),
                              SizedBox(width: 8),
                              Text(
                                _getRemainingTime(),
                                style: TextStyle(
                                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                  color: Colors.grey[700],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ] else ...[
                              TextButton(
                                onPressed: _onResendOtp,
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
                        ),
                        SizedBox(height: Dimensions.PADDING_SIZE_EXTRA_LARGE),
                        _buildTransactionDetails(controller),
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
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: (_isButtonEnabled && !_isLoading) 
                        ? _onSubmitOtp
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: PrimaryColor,
                      disabledBackgroundColor: Colors.grey[300],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      elevation: 0,
                    ),
                    child: _isLoading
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
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTransactionDetails(AddMoneyController controller) {
    return Container(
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

import 'dart:async';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/view/screens/transactions/trns_add_money_success_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TrnsAddMoneyOtpController extends GetxController {
  final TextEditingController otpTextController = TextEditingController();
  RxInt remainingTime = 120.obs;
  RxBool isButtonEnabled = false.obs;
  RxBool isLoading = false.obs;
  
  String accountNumber = '';
  String accountHolderName = '';
  String remarks = '';
  double amount = 0.0;
  double transactionFee = 0.0;
  double totalAmount = 0.0;

  late Timer _timer;

  @override
  void onInit() {
    super.onInit();
    
    if (Get.arguments != null) {
      accountNumber = Get.arguments['accountNumber'] ?? '';
      accountHolderName = Get.arguments['accountHolderName'] ?? '';
      remarks = Get.arguments['remarks'] ?? '';
      amount = Get.arguments['amount'] ?? 0.0;
      transactionFee = Get.arguments['transactionFee'] ?? 0.0;
      totalAmount = Get.arguments['totalAmount'] ?? 0.0;
    }
    
    startTimer();
  }

  @override
  void onClose() {
    _timer.cancel();
    super.onClose();
  }

  void startTimer() {
    remainingTime.value = 120;
    _timer = Timer.periodic(Duration(seconds: 1), (Timer timer) {
      if (remainingTime.value > 0) {
        remainingTime.value--;
      } else {
        timer.cancel();
        showOtpExpiredDialog();
      }
    });
  }

  void showOtpExpiredDialog() {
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

  String getRemainingTime() {
    int minutes = remainingTime.value ~/ 60;
    int seconds = remainingTime.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void onResendOtp() {
    _timer.cancel();
    otpTextController.clear();
    isButtonEnabled.value = false;
    startTimer();
    
    Get.snackbar(
      'OTP Sent',
      'A new OTP has been sent to your registered mobile number',
      backgroundColor: Colors.green[100],
      colorText: Colors.green[900],
    );
  }

  void onOtpChanged(String value) {
    isButtonEnabled.value = value.length == 6;
  }

  Future<void> onSubmitOtp() async {
    final otpText = otpTextController.text;
    
    if (otpText.length != 6) {
      Get.snackbar(
        'Error',
        'Please enter 6-digit OTP',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
      return;
    }

    isLoading.value = true;
    await Future.delayed(Duration(seconds: 2));
    _timer.cancel();
    
    Get.off(
      () => TrnsAddMoneySuccessScreen(),
      arguments: {
        'accountNumber': accountNumber,
        'accountHolderName': accountHolderName,
        'amount': amount,
        'transactionFee': transactionFee,
        'totalAmount': totalAmount,
        'transactionId': 'TXN${DateTime.now().millisecondsSinceEpoch}',
      },
    );
  }
}

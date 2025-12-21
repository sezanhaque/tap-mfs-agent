import 'package:agentapp/data/repository/add_money_repo.dart';
import 'package:agentapp/models/account_list_response.dart';
import 'package:agentapp/models/add_money_charge_response.dart';
import 'package:agentapp/models/tbl_add_money_init_response.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddMoneyController extends GetxController implements GetxService {
  final AddMoneyRepo addMoneyRepo;
  final SharedPreferences sharedPreferences;

  AddMoneyController({
    required this.addMoneyRepo,
    required this.sharedPreferences,
  });

  // Loading states
  bool _isLoading = false;
  bool _isNextLoading = false;
  bool get isLoading => _isLoading;
  bool get isNextLoading => _isNextLoading;

  set isLoading(bool val) {
    if (val != _isLoading) {
      _isLoading = val;
      update();
    }
  }

  set isNextLoading(bool val) {
    if (val != _isNextLoading) {
      _isNextLoading = val;
      update();
    }
  }

  // Form Controllers
  TextEditingController amountTextController = TextEditingController();
  TextEditingController pinTextController = TextEditingController();
  TextEditingController otpTextController = TextEditingController();
  TextEditingController accountNumberController = TextEditingController();
  TextEditingController accountHolderNameController = TextEditingController();
  TextEditingController remarksController = TextEditingController();

  // Transaction Data
  String accountNumber = '';
  String accountHolderName = '';
  String remarks = '';
  double amount = 0.0;
  double transactionFee = 0.0;
  double totalAmount = 0.0;
  String transactionId = '';
  String bankCode = '240';
  bool acceptTerms = false;

  // Account List
  List<AccountListResponse> savedAccounts = [];

  // Error handling
  String errorMessage = '';

  // Constants
  final double minAmount = 100.0;
  final double maxAmount = 500000.0;

  @override
  void onInit() {
    super.onInit();
    resetState();
  }

  void resetState() {
    amountTextController.clear();
    pinTextController.clear();
    otpTextController.clear();
    accountNumberController.clear();
    accountHolderNameController.clear();
    remarksController.clear();

    accountNumber = '';
    accountHolderName = '';
    remarks = '';
    amount = 0.0;
    transactionFee = 0.0;
    totalAmount = 0.0;
    transactionId = '';
    bankCode = '240';
    acceptTerms = false;
    errorMessage = '';
    savedAccounts = [];

    update();
  }

  void setAccountDetails({
    required String accNumber,
    required String accHolderName,
    String? accRemarks,
  }) {
    accountNumber = accNumber;
    accountHolderName = accHolderName;
    remarks = accRemarks ?? '';
    accountNumberController.text = accNumber;
    accountHolderNameController.text = accHolderName;
    remarksController.text = remarks;
    update();
  }

  void setTermsAccepted(bool value) {
    acceptTerms = value;
    update();
  }

  bool validateAmount() {
    final text = amountTextController.text;
    if (text.isEmpty) {
      return false;
    }
    final amt = double.tryParse(text);
    return amt != null && amt >= minAmount && amt <= maxAmount;
  }

  bool validatePin() {
    return pinTextController.text.isNotEmpty &&
        pinTextController.text.length == 4;
  }

  bool validateOtp() {
    return otpTextController.text.isNotEmpty &&
        otpTextController.text.length == 6;
  }

  /// Fetch saved accounts list
  Future<Response> fetchAccountList() async {
    _isLoading = true;
    update();

    try {
      final response = await addMoneyRepo.getAccountList(bankCode, 2);
      _isLoading = false;
      update();

      if (response.statusCode == 200) {
        if (response.body is List) {
          savedAccounts = (response.body as List)
              .map((e) => AccountListResponse.fromJson(e))
              .toList();
        } else {
          savedAccounts = [];
        }
      } else {
        errorMessage = response.body['message'] ?? 'Failed to fetch accounts';
      }
      return response;
    } catch (e) {
      _isLoading = false;
      errorMessage = 'Failed to connect to server';
      update();
      rethrow;
    }
  }

  /// Get add money charge/fee
  Future<Response> getAddMoneyCharge() async {
    _isNextLoading = true;
    update();

    try {
      amount = double.tryParse(amountTextController.text) ?? 0.0;
      final response = await addMoneyRepo.getAddMoneyCharge(
        amount.toString(),
        bankCode,
      );

      _isNextLoading = false;
      update();

      if (response.statusCode == 200) {
        final chargeResponse = AddMoneyChargeResponse.fromJson(response.body);
        transactionFee = double.tryParse(chargeResponse.transactionFee) ?? 0.0;
        totalAmount = amount + transactionFee;
      } else {
        errorMessage =
            response.body['message'] ?? 'Failed to get transaction fee';
      }
      return response;
    } catch (e) {
      _isNextLoading = false;
      errorMessage = 'Failed to connect to server';
      update();
      rethrow;
    }
  }

  /// Initialize add money transaction (send OTP)
  Future<Response> initAddMoney({bool isSave = false}) async {
    _isLoading = true;
    update();

    try {
      final response = await addMoneyRepo.tblAddMoneyInit(
        accountName: accountHolderName,
        accountNumber: accountNumber,
        pin: pinTextController.text,
        purpose: remarks.isEmpty ? 'Add Money' : remarks,
        amount: amount.toString(),
        isSave: isSave,
        bankCode: bankCode,
      );

      _isLoading = false;
      update();

      if (response.statusCode == 200) {
        final initResponse = TBLAddMoneyInitResponse.fromJson(response.body);
        transactionId = initResponse.transactionId;
      } else {
        errorMessage = response.body['message'] ?? 'Failed to send OTP';
      }
      return response;
    } catch (e) {
      _isLoading = false;
      errorMessage = 'Failed to connect to server';
      update();
      rethrow;
    }
  }

  /// Complete add money transaction (verify OTP)
  Future<Response> completeAddMoney() async {
    _isLoading = true;
    update();

    try {
      final response = await addMoneyRepo.tblAddMoneyComplete(
        transactionId: transactionId,
        otp: otpTextController.text,
      );

      _isLoading = false;
      update();

      if (response.statusCode != 200) {
        errorMessage = response.body['message'] ?? 'Transaction failed';
      }
      return response;
    } catch (e) {
      _isLoading = false;
      errorMessage = 'Failed to connect to server';
      update();
      rethrow;
    }
  }

  /// Resend OTP
  Future<Response> resendOtp() async {
    return await initAddMoney();
  }
}

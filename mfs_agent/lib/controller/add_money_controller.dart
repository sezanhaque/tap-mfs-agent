import 'package:agentapp/services/telemetry.dart';
import 'package:agentapp/data/repository/add_money_repo.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/models/account_list_response.dart';
import 'package:agentapp/models/add_money_charge_response.dart';
import 'package:agentapp/models/tbl_add_money_init_response.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helper/route_helper.dart';
import '../view/commonComponents/custom_snackbar.dart';

class AddMoneyController extends GetxController implements GetxService {
  final AddMoneyRepo addMoneyRepo;
  final SharedPreferences sharedPreferences;

  AddMoneyController({
    required this.addMoneyRepo,
    required this.sharedPreferences,
  });

  // Loading states
  RxBool isLoading = false.obs;
  RxBool isButtonLoading = false.obs;

  // Form Controllers
  RxBool isAccountInputFormValid = false.obs;

  TextEditingController amountTextController = TextEditingController();
  FocusNode amountFocusNode = FocusNode();

  RxString otp = "".obs;
  FocusNode otpFocusNode = FocusNode();

  // Account Number Field
  TextEditingController accountNumberController = TextEditingController();
  FocusNode accountNumberFocusNode = FocusNode();
  Function accountNumberValidator = FormBuilderValidators.compose([
    FormBuilderValidators.required(errorText: "required".tr),
    FormBuilderValidators.minLength(6, errorText: "min_length".trArgs(['6'])),
    FormBuilderValidators.maxLength(20, errorText: "max_length".trArgs(['20'])),
    FormBuilderValidators.match(
      RegExp(r'[a-zA-Z0-9]'),
      errorText: "invalid_account_number".tr,
    ),
  ]);
  List<TextInputFormatter> accountNumberInputFormatters = [
    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
  ];

  // Account Holder Name Field
  TextEditingController accountHolderNameController = TextEditingController();
  FocusNode accountHolderNameFocusNode = FocusNode();
  Function accountHolderNameValidator = FormBuilderValidators.compose([
    FormBuilderValidators.required(errorText: "required".tr),
    FormBuilderValidators.minLength(2, errorText: "min_length".trArgs(['2'])),
    FormBuilderValidators.maxLength(50, errorText: "max_length".trArgs(['50'])),
    FormBuilderValidators.match(RegExp(r'[a-zA-Z]')),
  ]);
  List<TextInputFormatter> accountHolderNameInputFormatters = [
    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
  ];

  TextEditingController remarksController = TextEditingController();
  FocusNode remarksFocusNode = FocusNode();

  GlobalKey<FormBuilderState> accountInputFormKey =
      GlobalKey<FormBuilderState>();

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
  double chargeAmount = 0.0;
  double startingBalance = 0.0;
  RxBool isSave = false.obs;

  // Account List
  List<AccountListResponse> savedAccounts = [];

  // Error handling
  String errorMessage = '';

  // Constants
  final double minAmount = 100.0;
  final double maxAmount = 500000.0;
  final RxString currentBalance = "".obs;
  final RxBool isValidAmount = false.obs;
  final bool simulateDemoAccount = false;

  String get projectedBalance => (startingBalance + amount).toStringAsFixed(2);

  @override
  void onInit() {
    super.onInit();
    resetState();
  }

  @override
  void onClose() {
    isAccountInputFormValid.close();
    amountTextController.dispose();
    accountNumberController.dispose();
    accountHolderNameController.dispose();
    remarksController.dispose();
    amountFocusNode.dispose();
    otpFocusNode.dispose();
    accountNumberFocusNode.dispose();
    accountHolderNameFocusNode.dispose();
    remarksFocusNode.dispose();
    super.onClose();
  }

  void resetState() {
    resetAccountInputFields();

    amountTextController.clear();

    amount = 0.0;
    transactionFee = 0.0;
    totalAmount = 0.0;
    transactionId = '';
    bankCode = '240';
    acceptTerms = false;
    startingBalance = 0.0;
    errorMessage = '';
    isSave.value = false;
    savedAccounts = [];

    isLoading.value = false;
    otp.value = "";

    update();
  }

  void resetAccountInputFields() {
    accountNumberController.clear();
    accountHolderNameController.clear();
    remarksController.clear();

    accountNumber = '';
    accountHolderName = '';
    remarks = '';

    isAccountInputFormValid.value = false;
  }

  void setAccountDetails({
    required String accNumber,
    required String accHolderName,
    String? accRemarks,
  }) {
    accountNumber = accNumber;
    accountHolderName = accHolderName;
    remarks = accRemarks ?? '';
    update();
  }

  void onTextInputChange({
    required String formControlName,
    required String value,
  }) {
    final formState = accountInputFormKey.currentState;
    if (formState == null) return;

    // Validate only the touched field (shows its error if any)
    formState.fields[formControlName]?.validate();

    // Compute full-form validity for button WITHOUT showing errors
    bool isValid = true;
    for (final field in formState.fields.values) {
      if (!field.isValid) {
        isValid = false;
        break;
      }
    }

    isAccountInputFormValid.value = isValid;
  }

  void setTermsAccepted(bool value) {
    acceptTerms = value;
    update();
  }

  Future<void> getCurrentBalance() async {
    isLoading.value = true;

    try {
      Response response = await addMoneyRepo.getCurrentBalance();

      if (response.statusCode == 200 &&
          response.body["currentBalance"] != null) {
        currentBalance.value = double.tryParse(
          response.body["currentBalance"],
        )!.toStringAsFixed(2);
      } else {
        showCustomSnackBar(
          response.body is Map
              ? (response.body['message'] ?? 'failed_to_fetch_balance'.tr)
              : 'failed_to_fetch_balance'.tr,
          isError: true,
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint(e.toString());
      }
      showCustomSnackBar('failed_to_fetch_balance'.tr, isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  void validateAmount() {
    final text = amountTextController.text;
    final value = double.tryParse(text);
    isValidAmount.value =
        value != null && value >= minAmount && value <= maxAmount;
  }

  String getAmountValidationMessage() {
    final amount = double.tryParse(amountTextController.text);

    if (amount == null) {
      return 'valid_amount'.tr;
    } else if (amount < minAmount) {
      return "min_amount_args".trArgs([minAmount.toString()]);
    } else if (amount > maxAmount) {
      return "max_amount_args".trArgs([maxAmount.toString()]);
    }

    return "";
  }

  Future<void> onAmountNextButtonPressed() async {
    final String checkValidation = getAmountValidationMessage();
    if (checkValidation.isNotEmpty) {
      showCustomSnackBar(checkValidation, isError: true);
      return;
    }

    startingBalance = double.tryParse(currentBalance.value) ?? 0.0;

    isButtonLoading.value = true;

    try {
      final Response response = await getAddMoneyCharge();

      if (response.statusCode == 200) {
        isButtonLoading.value = false;
        Get.toNamed(
          RouteHelper.getAddMoneySummaryScreen(),
          arguments: {
            'currentBalance': double.tryParse(currentBalance.value) ?? 0.0,
          },
        );
      } else {
        showCustomSnackBar(errorMessage, isError: true);
      }
    } catch (e) {
      showCustomSnackBar('Failed to connect to server', isError: true);
    } finally {
      isButtonLoading.value = false;
    }
  }

  bool validateOtp() {
    return otp.value.isNotEmpty && otp.value.length == 6;
  }

  List<AccountListResponse> demoAccounts = [
    AccountListResponse(
      accountName: 'John Doe',
      accountNumber: '1234567890',
      bankCode: '240',
    ),
    AccountListResponse(
      accountName: 'Jane Smith',
      accountNumber: '0987654321',
      bankCode: '240',
    ),
    AccountListResponse(
      accountName: 'Alice Johnson',
      accountNumber: '1122334455',
      bankCode: '240',
    ),
    AccountListResponse(
      accountName: 'Bob Williams',
      accountNumber: '5566778899',
      bankCode: '240',
    ),
    AccountListResponse(
      accountName: 'Charlie Brown',
      accountNumber: '6677889900',
      bankCode: '240',
    ),
    AccountListResponse(
      accountName: 'Diana Prince',
      accountNumber: '7788990011',
      bankCode: '240',
    ),
    AccountListResponse(
      accountName: 'Ethan Hunt',
      accountNumber: '8899001122',
      bankCode: '240',
    ),
    AccountListResponse(
      accountName: 'Fiona Gallagher',
      accountNumber: '9900112233',
      bankCode: '240',
    ),
  ];

  /// Fetch saved accounts list
  Future<Response> fetchAccountList() async {
    isLoading.value = true;

    try {
      final response = await addMoneyRepo.getAccountList(bankCode, 2);
      isLoading.value = false;

      if (response.statusCode == 200) {
        if (response.body is List && response.body.isNotEmpty) {
          savedAccounts = (response.body as List)
              .map((e) => AccountListResponse.fromJson(e))
              .toList();
        } else {
          savedAccounts = simulateDemoAccount ? demoAccounts : [];
        }
      } else {
        errorMessage = response.body is Map
            ? (response.body['message'] ?? 'Failed to fetch accounts')
            : 'Failed to fetch accounts';
        showCustomSnackBar(errorMessage, isError: true);
      }
      return response;
    } catch (e) {
      isLoading.value = false;
      errorMessage = 'Failed to connect to server';
      showCustomSnackBar(errorMessage, isError: true);
      rethrow;
    }
  }

  /// Get add money charge/fee
  Future<Response> getAddMoneyCharge() async {
    try {
      amount = double.tryParse(amountTextController.text) ?? 0.0;
      final response = await addMoneyRepo.getAddMoneyCharge(
        amount.toString(),
        bankCode,
      );

      if (response.statusCode == 200) {
        final chargeResponse = AddMoneyChargeResponse.fromJson(response.body);
        transactionFee = double.tryParse(chargeResponse.transactionFee) ?? 0.0;
        totalAmount = amount + transactionFee;
      } else {
        errorMessage = response.body is Map
            ? (response.body['message'] ?? 'Failed to get transaction fee')
            : 'Failed to get transaction fee';
        showCustomSnackBar(errorMessage, isError: true);
      }
      return response;
    } catch (e) {
      errorMessage = 'Failed to connect to server';
      showCustomSnackBar(errorMessage, isError: true);
      rethrow;
    }
  }

  /// Initialize add money transaction (send OTP)
  Future<void> initAddMoney() async {
    isButtonLoading.value = true;

    try {
      final response = await addMoneyRepo.tblAddMoneyInit(
        accountName: accountHolderName,
        accountNumber: accountNumber,
        purpose: remarks.isEmpty ? 'Add Money' : remarks,
        amount: amount.toString(),
        isSave: isSave.value,
        bankCode: bankCode,
      );

      if (response.statusCode == 200) {
        final initResponse = TBLAddMoneyInitResponse.fromJson(response.body);
        transactionId = initResponse.transactionId;

        Get.toNamed(RouteHelper.getAddMoneyOtpScreen());
      } else {
        errorMessage = response.body is Map
            ? (response.body['message'] ?? 'Failed to send OTP')
            : 'Failed to send OTP';
        showCustomSnackBar(errorMessage, isError: true);
      }
    } catch (e) {
      errorMessage = 'Failed to connect to server';
      showCustomSnackBar(errorMessage, isError: true);
    } finally {
      isButtonLoading.value = false;
    }
  }

  Future<void> onOTPSubmit() async {
    isButtonLoading.value = true;
    Telemetry.paymentStart('AddMoney');

    try {
      final response = await addMoneyRepo.tblAddMoneyComplete(
        transactionId: transactionId,
        otp: otp.value,
      );

      if (response.statusCode == 200) {
        Get.offAllNamed(RouteHelper.getAddMoneySuccessScreen());
        getCurrentBalance();
        Telemetry.paymentResult('AddMoney', success: true, amount: amount);
      } else {
        Telemetry.paymentResult('AddMoney', success: false);
        showCustomSnackBar(getResponseMessage(response));
      }
    } catch (e) {
      Telemetry.paymentResult('AddMoney', success: false);
      debugPrint("error on add money otp submit: ${e.toString()}");
      showCustomSnackBar("something_went_wrong".tr);
    } finally {
      isButtonLoading.value = false;
    }
  }

  /// Resend OTP
  Future<void> resendOtp() async {
    await initAddMoney();
  }
}

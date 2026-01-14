import 'package:agentapp/data/repository/add_money_repo.dart';
import 'package:agentapp/models/account_list_response.dart';
import 'package:agentapp/models/add_money_charge_response.dart';
import 'package:agentapp/models/tbl_add_money_init_response.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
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
  RxBool isAccountInputFormValid = false.obs;

  TextEditingController amountTextController = TextEditingController();
  FocusNode amountFocusNode = FocusNode();

  TextEditingController otpTextController = TextEditingController();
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
    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z]')),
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

  @override
  void onClose() {
    isAccountInputFormValid.close();
    amountTextController.dispose();
    otpTextController.dispose();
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
    otpTextController.clear();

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

  bool validateAmount() {
    final text = amountTextController.text;
    if (text.isEmpty) {
      return false;
    }
    final amt = double.tryParse(text);
    return amt != null && amt >= minAmount && amt <= maxAmount;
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
        if (response.body is List && response.body.isNotEmpty) {
          savedAccounts = (response.body as List)
              .map((e) => AccountListResponse.fromJson(e))
              .toList();
        } else {
          savedAccounts = [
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

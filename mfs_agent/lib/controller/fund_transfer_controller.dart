import 'package:agentapp/services/telemetry.dart';
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/api/api_result.dart';
import '../data/repository/fund_transfer_repo.dart';
import '../helper/route_helper.dart';
import '../models/fund_transfer/bank_account_list_request_model.dart';
import '../models/fund_transfer/bank_account_response_model.dart';
import '../models/fund_transfer/bank_info_model.dart';
import '../models/fund_transfer/fund_transfer_charge_request_model.dart';
import '../models/fund_transfer/fund_transfer_request_model.dart';
import '../services/fund_transfer_widget_service.dart';
import '../util/app_constants.dart';
import '../util/response_enum.dart';
import '../view/commonComponents/custom_dialog.dart';
import '../view/commonComponents/custom_snackbar.dart';

class FundTransferController extends GetxController {
  final FundTransferRepo repo;
  final SharedPreferences sharedPreferences;

  FundTransferController({required this.repo, required this.sharedPreferences});

  /// View construction lives in the service, not here.
  final FundTransferWidgetService widgetService =
      const FundTransferWidgetService();

  /// One flag per concern — a shared flag made unrelated screens spin.
  final RxBool isBankListLoading = false.obs;
  final RxBool isAccountListLoading = false.obs;
  final RxBool isBalanceLoading = false.obs;

  final TextEditingController searchController = TextEditingController();

  final RxList<BankInfoModel> bankList = <BankInfoModel>[].obs;
  final RxList<BankInfoModel> filteredBankList = <BankInfoModel>[].obs;
  BankInfoModel? selectedBank;

  Timer? _searchDebounce;
  Future<void>? _bankListRequest;

  /// Lowercased bank names, index-aligned with [bankList], so the search
  /// debounce does not re-lowercase the whole list on every keystroke.
  final List<String> _searchIndex = <String>[];

  static const Duration _searchDebounceDuration = Duration(milliseconds: 300);

  final RxList<BankAccountResponseModel> bankAccountList =
      <BankAccountResponseModel>[].obs;
  final RxString accountListError = "".obs;

  @override
  void onClose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    accountNumberController.dispose();
    accountHolderNameController.dispose();
    accountNumberFocusNode.dispose();
    accountHolderNameFocusNode.dispose();
    super.onClose();
  }

  /// Clears everything that belongs to a single transfer attempt. The
  /// controller outlives one transfer, so without this a second transfer
  /// starts pre-filled with the previous one's account, amount and fee.
  void resetFlow() {
    selectedBank = null;
    bankAccountList.clear();
    accountListError.value = "";

    accountNumberController.clear();
    accountHolderNameController.clear();
    shouldSaveAccount.value = false;
    isLinkAccountInputFormValid.value = false;

    currentBalance.value = "";
    isValidAmount.value = false;
    amount.value = 0.0;
    startingBalance.value = 0.0;
    transactionFee.value = 0.0;
    totalAmount.value = 0.0;

    isPinValid.value = false;
    isSubmitting.value = false;
    isButtonLoading.value = false;
  }

  // __________ Fund Transfer Screen : Start __________

  void prepareScreen() {
    resetFlow();
    searchController.clear();
    filterBankList();
    getBankList();
  }

  void onSearchChanged(String? _) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(_searchDebounceDuration, filterBankList);
  }

  void filterBankList() {
    final searchText = searchController.text.trim().toLowerCase();

    if (searchText.isEmpty) {
      filteredBankList.assignAll(bankList);
      return;
    }

    final matches = <BankInfoModel>[];
    for (int i = 0; i < bankList.length; i++) {
      if (_searchIndex[i].contains(searchText)) {
        matches.add(bankList[i]);
      }
    }
    filteredBankList.assignAll(matches);
  }

  /// In-memory cache: skips network when [bankList] is already populated.
  Future<void> getBankList({bool forceRefresh = false}) async {
    if (!forceRefresh && bankList.isNotEmpty) {
      filterBankList();
      return;
    }

    if (_bankListRequest != null) {
      await _bankListRequest;
      return;
    }

    _bankListRequest = _fetchBankList();
    try {
      await _bankListRequest;
    } finally {
      _bankListRequest = null;
    }
  }

  Future<void> _fetchBankList() async {
    isBankListLoading.value = true;

    try {
      final result = await repo.getBankList();

      switch (result) {
        case ApiSuccess(:final data):
          // Only banks the backend marks as transfer-capable belong in this
          // list; the same payload also drives Add Money.
          final list = data
              .where((bank) => bank.transferMoneyVisibility)
              .toList();

          bankList.assignAll(list);
          _searchIndex
            ..clear()
            ..addAll(list.map((bank) => bank.bankName.toLowerCase()));
          filterBankList();

        case ApiFailure(:final message, :final isHandledElsewhere):
          if (!isHandledElsewhere) {
            showCustomSnackBar(message, isError: true);
          }
      }
    } catch (_) {
      showCustomSnackBar('something_went_wrong'.tr, isError: true);
    } finally {
      isBankListLoading.value = false;
    }
  }

  void selectBank(BankInfoModel bank) {
    selectedBank = bank;
    // A new bank means a new attempt — drop anything the previous one left.
    bankAccountList.clear();
    accountListError.value = "";
    accountNumberController.clear();
    accountHolderNameController.clear();
  }

  // __________ Fund Transfer Screen : End __________

  // __________ Fund Transfer Bank Account List : Start __________

  final List<BankAccountResponseModel> demoAccounts = [
    BankAccountResponseModel(
      accountName: "Test",
      accountNumber: "123456789",
      bankCode: "240",
    ),
  ];

  Future<void> fetchBankAccountList() async {
    final BankInfoModel? bank = selectedBank;
    if (bank == null) return;

    isAccountListLoading.value = true;
    accountListError.value = "";

    try {
      final result = await repo.fetchBankAccountList(
        BankAccountListRequestModel(
          bankCode: bank.bankCode,
          linkedAccountListType: 2,
        ),
      );

      switch (result) {
        case ApiSuccess(:final data):
          bankAccountList.assignAll(data);
          // bankAccountList.assignAll(demoAccounts);

        case ApiFailure(:final message, :final isHandledElsewhere):
          bankAccountList.clear();
          if (!isHandledElsewhere) {
            accountListError.value = message;
          }
      }
    } catch (_) {
      bankAccountList.clear();
      accountListError.value = 'something_went_wrong'.tr;
    } finally {
      isAccountListLoading.value = false;
    }
  }

  /// Called when a saved account is tapped — prefills the fields the amount
  /// and submit screens read, so a linked account is a real shortcut rather
  /// than decoration.
  void selectSavedAccount(BankAccountResponseModel account) {
    accountNumberController.text = account.accountNumber ?? "";
    accountHolderNameController.text = account.accountName ?? "";
    shouldSaveAccount.value = false;
  }

  // __________ Fund Transfer Bank Account List : End __________

  // __________ Fund Transfer Bank Link Account List : Start __________

  RxBool shouldSaveAccount = false.obs;

  RxBool isLinkAccountInputFormValid = false.obs;

  // Account Number Field
  TextEditingController accountNumberController = TextEditingController();
  FocusNode accountNumberFocusNode = FocusNode();
  Function accountNumberValidator = FormBuilderValidators.compose([
    FormBuilderValidators.required(errorText: "required".tr),
    FormBuilderValidators.minLength(6, errorText: "min_length".trArgs(['6'])),
    FormBuilderValidators.maxLength(20, errorText: "max_length".trArgs(['20'])),
    FormBuilderValidators.match(
      RegExp(r'[a-zA-Z0-9-]'),
      errorText: "invalid_account_number".tr,
    ),
  ]);
  List<TextInputFormatter> accountNumberInputFormatters = [
    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9-]')),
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

  /// The form key belongs to the link-account screen, not to this controller —
  /// a `GlobalKey` held here would be shared by two screen instances if the
  /// route were ever pushed twice.
  void onTextInputChange({
    required GlobalKey<FormBuilderState> formKey,
    required String formControlName,
    required String value,
  }) {
    final formState = formKey.currentState;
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

    isLinkAccountInputFormValid.value = isValid;
  }

  // __________ Fund Transfer Bank Link Account List : End __________

  // __________ Fund Transfer Bank Amount Input : Start __________
  final RxString currentBalance = "".obs;
  final RxBool isValidAmount = false.obs;
  final RxBool isButtonLoading = false.obs;
  final RxDouble amount = 0.0.obs;
  final RxDouble startingBalance = 0.0.obs;
  final RxDouble transactionFee = 0.0.obs;
  final RxDouble totalAmount = 0.0.obs;

  String get projectedBalance =>
      (startingBalance.value - totalAmount.value).toStringAsFixed(2);

  /// Smallest and largest single transfer the client will attempt. The server
  /// is still authoritative; this only avoids a pointless round trip.
  static const double minTransferAmount = 1.0;
  static const double maxTransferAmount = 500000.0;

  Future<void> getCurrentBalance() async {
    isBalanceLoading.value = true;

    try {
      final result = await repo.getCurrentBalance();

      switch (result) {
        case ApiSuccess(:final data):
          currentBalance.value = data.toStringAsFixed(2);

        case ApiFailure(:final isHandledElsewhere):
          if (!isHandledElsewhere) {
            showCustomSnackBar('failed_to_fetch_balance'.tr, isError: true);
          }
      }
    } catch (e) {
      if (!kReleaseMode) {
        debugPrint(e.toString());
      }
      showCustomSnackBar('failed_to_fetch_balance'.tr, isError: true);
    } finally {
      isBalanceLoading.value = false;
    }
  }

  String getAmountValidationMessage(double? value) {
    if (value == null || value <= 0) {
      return 'valid_amount'.tr;
    }

    final double? balance = double.tryParse(currentBalance.value);
    if (balance != null && value > balance) {
      return "insufficient_funds".tr;
    }

    if (value < minTransferAmount) {
      return 'min_amount_args'.trArgs([minTransferAmount.toStringAsFixed(0)]);
    }

    if (value > maxTransferAmount) {
      return 'max_amount_args'.trArgs([maxTransferAmount.toStringAsFixed(0)]);
    }

    return "";
  }

  Future<void> onAmountNextButtonPressed(String value) async {
    if (isButtonLoading.value) return;

    final BankInfoModel? bank = selectedBank;
    if (bank == null) {
      _abortToBankList();
      return;
    }

    final double? parsedAmount = double.tryParse(value);
    final String checkValidation = getAmountValidationMessage(parsedAmount);
    if (checkValidation.isNotEmpty) {
      showCustomSnackBar(checkValidation, isError: true);
      return;
    }

    amount.value = parsedAmount!;
    startingBalance.value = double.tryParse(currentBalance.value) ?? 0.0;
    isButtonLoading.value = true;

    try {
      final bool feeResolved = await fetchTransferFee(bank);
      if (!feeResolved) return;

      // Gate on amount + fee, not amount alone — the fee is also debited.
      if (totalAmount.value > startingBalance.value) {
        showCustomSnackBar('insufficient_funds'.tr, isError: true);
        return;
      }

      Get.toNamed(RouteHelper.getFundTransferSummaryScreenRoute());
    } finally {
      isButtonLoading.value = false;
    }
  }

  /// Fetches the transfer charge and populates [transactionFee] /
  /// [totalAmount]. Returns whether the fee is usable; the caller owns the
  /// user-facing error so a single failure cannot raise two snackbars.
  Future<bool> fetchTransferFee(BankInfoModel bank) async {
    final String? walletNumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    );

    if (walletNumber == null || walletNumber.isEmpty) {
      showCustomSnackBar('something_went_wrong'.tr, isError: true);
      return false;
    }

    try {
      final result = await repo.fetchTransferFee(
        FundTransferChargeRequestModel(
          bankCode: bank.bankCode,
          walletNumber: walletNumber,
          amount: amount.value.toStringAsFixed(2),
        ),
      );

      switch (result) {
        case ApiSuccess(:final data):
          transactionFee.value = data.transactionFee ?? 0.0;
          totalAmount.value = amount.value + transactionFee.value;
          return true;

        case ApiFailure(:final message, :final isHandledElsewhere):
          if (!isHandledElsewhere) {
            showCustomSnackBar(message, isError: true);
          }
          return false;
      }
    } catch (_) {
      showCustomSnackBar('something_went_wrong'.tr, isError: true);
      return false;
    }
  }

  /// The controller can be recreated without a selected bank (backgrounded
  /// process, deep link). Bail out to the list instead of dereferencing null.
  void _abortToBankList() {
    showCustomSnackBar('something_went_wrong'.tr, isError: true);
    Get.offNamed(RouteHelper.getFundTransferScreenRoute());
  }

  // __________ Fund Transfer Bank Amount Input : End __________

  // __________ Fund Transfer Bank Submit : Start __________
  RxBool isPinValid = false.obs;
  final RxBool isSubmitting = false.obs;

  /// Submits the transfer and reports whether it succeeded, so the submit
  /// screen — which owns the PIN field — knows when to clear it. The PIN is
  /// deliberately not held on this controller: `PinCodeTextField` disposes the
  /// controller it is given, so that object has to be created per screen mount.
  Future<bool> submitFundTransfer({required String pin}) async {
    // Guard against a repeated slide / retry causing a duplicate debit.
    if (isSubmitting.value) return false;

    final BankInfoModel? bank = selectedBank;
    if (bank == null) {
      showErrorDialogMessage(message: 'something_went_wrong'.tr);
      return false;
    }

    isSubmitting.value = true;
    Telemetry.paymentStart('FundTransfer');

    bool succeeded = false;

    // Tracked separately so the catch block can never pop a success/error
    // dialog that was already opened in place of the processing dialog.
    bool isProcessingDialogOpen = false;

    void closeProcessingDialog() {
      if (isProcessingDialogOpen && (Get.isDialogOpen ?? false)) {
        Get.back();
        isProcessingDialogOpen = false;
      }
    }

    try {
      showProcessingDialog();
      isProcessingDialogOpen = true;

      final FundTransferRequestModel request = FundTransferRequestModel(
        accountName: accountHolderNameController.text,
        accountNumber: accountNumberController.text,
        isSave: shouldSaveAccount.value,
        purpose: "",
        bankCode: bank.bankCode,
        pin: base64.encode(utf8.encode(pin)),
        amount: amount.value.toStringAsFixed(2),
      );

      final result = await repo.fundTransfer(request);

      closeProcessingDialog();

      switch (result) {
        case ApiSuccess(:final data):
          switch (StatusCode.parse(data.statusCode ?? '')) {
            case StatusCode.success:
              showSuccessDialog(
                bodyContent: widgetService.successDialogBodyContent(
                  controller: this,
                  payload: data,
                  descText: "${bank.bankName} ${'transferred_successfully'.tr}",
                ),
                footerContent: widgetService.successDialogFooterContent(),
                onClose: () => backToDashboard(),
                footerWidgetOnTap: () => backToDashboard(),
              );
              succeeded = true;
              Telemetry.paymentResult(
                'FundTransfer',
                success: true,
                amount: amount.value,
              );

            case StatusCode.error:
              Telemetry.paymentResult('FundTransfer', success: false);
              showErrorDialogMessage(
                message: data.message ?? 'something_went_wrong'.tr,
              );
          }

        case ApiFailure(:final message, :final isHandledElsewhere):
          Telemetry.paymentResult('FundTransfer', success: false);
          if (!isHandledElsewhere) {
            showErrorDialogMessage(message: message);
          }
      }
    } catch (e) {
      Telemetry.paymentResult('FundTransfer', success: false);
      closeProcessingDialog();
      showErrorDialogMessage();
    } finally {
      isProcessingDialogOpen = false;
      isSubmitting.value = false;
      isPinValid.value = false;
    }

    return succeeded;
  }

  void backToDashboard() {
    Get.offAllNamed(RouteHelper.getDashboardRoute());
  }

  // __________ Fund Transfer Bank Submit : End __________
}

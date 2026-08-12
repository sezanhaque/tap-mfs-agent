import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_svg/svg.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/repository/fund_transfer_repo.dart';
import '../helper/app_utlis.dart';
import '../helper/colors_utils.dart';
import '../helper/route_helper.dart';
import '../helper/ui_utils.dart';
import '../models/fund_transfer/bank_account_link_request_model.dart';
import '../models/fund_transfer/bank_account_list_request_model.dart';
import '../models/fund_transfer/bank_account_response_model.dart';
import '../models/fund_transfer/bank_info_model.dart';
import '../models/fund_transfer/fund_transfer_charge_request_model.dart';
import '../models/fund_transfer/fund_transfer_charge_response_model.dart';
import '../models/fund_transfer/fund_transfer_request_model.dart';
import '../models/fund_transfer/fund_transfer_response_model.dart';
import '../util/app_constants.dart';
import '../util/date_time_util.dart';
import '../util/dimensions.dart';
import '../util/image_constants.dart';
import '../util/response_enum.dart';
import '../view/commonComponents/card.dart';
import '../view/commonComponents/custom_dialog.dart';
import '../view/commonComponents/custom_snackbar.dart';
import '../view/commonComponents/info_cell.dart';

class FundTransferController extends GetxController {
  final FundTransferRepo repo;
  final SharedPreferences sharedPreferences;

  FundTransferController({required this.repo, required this.sharedPreferences});

  final RxBool isLoading = false.obs;
  final TextEditingController searchController = TextEditingController();

  final RxList<BankInfoModel> bankList = <BankInfoModel>[].obs;
  final RxList<BankInfoModel> filteredBankList = <BankInfoModel>[].obs;
  BankInfoModel? selectedBank;

  Timer? _searchDebounce;
  Future<void>? _bankListRequest;

  static const Duration _searchDebounceDuration = Duration(milliseconds: 300);

  final RxList<BankAccountResponseModel> bankAccountList =
      <BankAccountResponseModel>[].obs;

  @override
  void onClose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    super.onClose();
  }

  // __________ Fund Transfer Screen : Start __________

  void prepareScreen() {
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
    } else {
      filteredBankList.assignAll(
        bankList.where(
              (item) => item.bankName.toLowerCase().contains(searchText),
        ),
      );
    }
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
    isLoading.value = true;

    try {
      final response = await repo.getBankList();

      if (response.statusCode == 200) {
        final list = response.body != null
            ? List<BankInfoModel>.from(
          (response.body as List).map(
                (entity) => BankInfoModel.fromJson(entity),
          ),
        )
            : <BankInfoModel>[];

        bankList.assignAll(list);
        filterBankList();
      } else {
        showCustomSnackBar(getResponseMessage(response), isError: true);
      }
    } catch (_) {
      showCustomSnackBar('something_went_wrong'.tr, isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  void selectBank(BankInfoModel bank) {
    selectedBank = bank;
    Get.toNamed(RouteHelper.getFundTransferBankInfoScreenRoute());
  }

  // __________ Fund Transfer Screen : End __________

  // __________ Fund Transfer Bank Account List : Start __________

  Future<void> fetchBankAccountList() async {
    isLoading.value = true;

    try {
      final response = await repo.fetchBankAccountList(
        BankAccountListRequestModel(
          bankCode: selectedBank!.bankCode,
          linkedAccountListType: 2,
        ),
      );

      if (response.statusCode == 200) {
        final list = response.body != null
            ? List<BankAccountResponseModel>.from(
          (response.body as List).map(
                (e) => BankAccountResponseModel.fromJson(e),
          ),
        )
            : <BankAccountResponseModel>[];

        bankAccountList.assignAll(list);
      } else {
        showCustomSnackBar(getResponseMessage(response), isError: true);
      }
    } catch (_) {
      showCustomSnackBar('something_went_wrong'.tr, isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  // __________ Fund Transfer Bank Account List : End __________

  // __________ Fund Transfer Bank Link Account List : Start __________

  RxBool shouldSaveAccount = false.obs;

  RxBool isLinkAccountInputFormValid = false.obs;
  GlobalKey<FormBuilderState> linkAccountInputFormKey =
  GlobalKey<FormBuilderState>();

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

  void onTextInputChange({
    required String formControlName,
    required String value,
  }) {
    final formState = linkAccountInputFormKey.currentState;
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

  Future<void> linkAccount() async {
    isLoading.value = true;

    try {
      final response = await repo.linkAccount(
        BankAccountLinkRequestModel(
          accountName: accountHolderNameController.text,
          accountNumber: accountNumberController.text,
          bankCode: selectedBank?.bankCode ?? "",
        ),
      );
      if (response.statusCode == 200) {} else {
        showCustomSnackBar(getResponseMessage(response), isError: true);
      }
    } catch (_) {
      showCustomSnackBar('something_went_wrong'.tr, isError: true);
    } finally {
      isLoading.value = false;
    }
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

  Future<void> getCurrentBalance() async {
    isLoading.value = true;

    try {
      Response response = await repo.getCurrentBalance();

      if (response.statusCode == 200 &&
          response.body["currentBalance"] != null) {
        currentBalance.value = double.tryParse(
          response.body["currentBalance"],
        )!.toStringAsFixed(2);
      } else {
        showCustomSnackBar(getResponseMessage(response), isError: true);
      }
    } catch (e) {
      if (!kReleaseMode) {
        debugPrint(e.toString());
      }
      showCustomSnackBar('failed_to_fetch_balance'.tr, isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  String getAmountValidationMessage() {
    if (amount.value == 0.0) {
      return 'valid_amount'.tr;
    }

    return "";
  }

  Future<void> onAmountNextButtonPressed(String value) async {
    amount.value = double.tryParse(value)!;
    final String checkValidation = getAmountValidationMessage();
    if (checkValidation.isNotEmpty) {
      showCustomSnackBar(checkValidation, isError: true);
      return;
    }
    startingBalance.value = double.tryParse(currentBalance.value) ?? 0.0;
    isButtonLoading.value = true;

    try {
      final Response response = await fetchTransferFee();

      if (response.statusCode == 200) {
        Get.toNamed(RouteHelper.getFundTransferSummaryScreenRoute());
      } else {
        showCustomSnackBar(getResponseMessage(response), isError: true);
      }
    } catch (e) {
      showCustomSnackBar('Failed to connect to server', isError: true);
    } finally {
      isButtonLoading.value = false;
    }
  }

  /// Get fund transfer charge/fee
  Future<Response> fetchTransferFee() async {
    try {
      final response = await repo.fetchTransferFee(
        FundTransferChargeRequestModel(
          bankCode: selectedBank!.bankCode,
          walletNumber: sharedPreferences.getString(
            AppConstants.USER_MOBILE_NUMBER,
          )!,
          amount: amount.value.toStringAsFixed(2),
        ),
      );

      if (response.statusCode == 200) {
        final chargeResponse = FundTransferChargeResponseModel.fromJson(
          response.body,
        );
        transactionFee.value = chargeResponse.transactionFee ?? 0.0;
        totalAmount.value = amount.value + transactionFee.value;
      } else {
        showCustomSnackBar(getResponseMessage(response), isError: true);
      }
      return response;
    } catch (e) {
      showCustomSnackBar('Failed to connect to server', isError: true);
      rethrow;
    }
  }

  String getNewBalance() {
    final total = totalAmount.value;
    final currentBl = double.parse(currentBalance.value);
    final newBalance = currentBl - total;
    return newBalance.toStringAsFixed(2);
  }

  // __________ Fund Transfer Bank Amount Input : End __________

  // __________ Fund Transfer Bank Submit : Start __________
  RxBool isPinValid = false.obs;

  Future<void> submitFundTransfer({required String pin}) async {
    try {
      showProcessingDialog();

      final FundTransferRequestModel request = FundTransferRequestModel(
        accountName: accountHolderNameController.text,
        accountNumber: accountNumberController.text,
        isSave: shouldSaveAccount.value,
        purpose: "",
        bankCode: selectedBank!.bankCode,
        pin: pin,
        amount: amount.value.toStringAsFixed(2),
      );

      final response = await repo.fundTransfer(request);

      // Close the processing dialog
      if (Get.isDialogOpen!) {
        Get.back();
      }

      if (response.statusCode == 200 && response.body != null) {
        final fundTransferResponse = FundTransferResponseModel.fromJson(
          response.body,
        );

        final statusCode = StatusCode.parse(fundTransferResponse.statusCode!);

        if (StatusCode.success.value == statusCode) {
          showSuccessDialog(
            bodyContent: successDialogBodyContent(
              controller: this,
              payload: fundTransferResponse,
              descText:
              "${selectedBank!.bankName} ${'transferred_successfully'.tr}",
            ),
            onClose: () => backToDashboard(),
            footerWidgetOnTap: () => backToDashboard(),
          );
        } else if (StatusCode.error.value == statusCode) {
          showErrorDialogMessage(message: fundTransferResponse.message);
        } else {

        }
      } else {
        showCustomSnackBar(getResponseMessage(response), isError: true);
      }
    } catch (e) {
      showCustomSnackBar('Failed to connect to server', isError: true);
      rethrow;
    } finally {
      // Close the processing dialog
      if (Get.isDialogOpen!) {
        Get.back();
      }
    }
  }

    void backToDashboard() {
    Get.offAllNamed(RouteHelper.getDashboardRoute());
    }

    Widget getTransactionSummary({
    required FundTransferController controller,
    FundTransferResponseModel? payload,
    }) {
    return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
    Expanded(
    flex: 1,
    child: SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
    Text(
    "${"to".tr}: ${controller.selectedBank!.bankName}",
    style: TextStyle(
    fontSize: Dimensions.FONT_SIZE_DEFAULT,
    color: PrimaryColor,
    ),
    ),
    Text(
    "${"account_holder_name".tr}: ${controller.accountHolderNameController.text}",
    style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
    ),
    // SpaceVerticalMedium(),
    ],
    ),
    ),
    ),
    ],
    );
    }

    List<Widget> getTransactionInfoCells({
    required FundTransferController controller,
    FundTransferResponseModel? payload,
    }) {
    return [
    payload != null
    ? Row(
    children: [
    InfoCell(
    title: "transaction_number".tr,
    text: "${payload.transactionId}",
    enableCopy: true,
    ),
    SpaceHorizontalMedium(),
    InfoCell(
    title: "date".tr,
    text: DateTimeUtil.getCurrentDateTime(
    date: DateTime.now(),
    format: DateTimeUtil.DATE_TIME_FORMAT_1,
    ),
    ),
    ],
    )
        : SizedBox.shrink(),
    Row(
    children: [
    InfoCell(
    title: "amount".tr,
    text: "৳ ${controller.amount.value.toStringAsFixed(2)}",
    ),
    SpaceHorizontalMedium(),
    InfoCell(title: "commission".tr, text: "৳ 0.0"),
    ],
    ),
    Row(
    children: [
    InfoCell(
    title: "charge".tr,
    text: "৳ ${controller.transactionFee.value.toStringAsFixed(2)}",
    ),
    SpaceHorizontalMedium(),
    InfoCell(
    title: "net_amount".tr,
    text:
    "৳ ${(controller.amount.value + controller.transactionFee.value).toStringAsFixed(2)}",
    ),
    ],
    ),
    SpaceVerticalMedium(),
    CardWrap(
    cardWidth: double.maxFinite,
    color: COLOR_INPUT_TEXT_BACKGROUND,
    child: Padding(
    padding: const EdgeInsets.all(15.0),
    child: Center(
    child: Text(
    "${"new_balance".tr} ৳ $projectedBalance",
    textAlign: TextAlign.center,
    style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
    ),
    ),
    ),
    ),
    ];
    }

    Widget successDialogBodyContent({
    required FundTransferController controller,
    required FundTransferResponseModel payload,
    required String descText,
    }) {
    return Column(
    children: [
    Text(
    "congratulations".tr,
    style: TextStyle(
    color: PrimaryColor,
    fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE + 2,
    ),
    ),
    SpaceVerticalMedium(),
    RichText(
    textAlign: TextAlign.center,
    text: TextSpan(
    style: TextStyle(color: Colors.black),
    children: <TextSpan>[
    TextSpan(
    text: "৳ ${controller.totalAmount.value.toStringAsFixed(2)}",
    style: TextStyle(color: PrimaryColor),
    ),
    TextSpan(text: " $descText"),
    ],
    ),
    ),
    SpaceVerticalMedium(),
    CardWrap(
    cardWidth: double.maxFinite,
    color: COLOR_INPUT_TEXT_BACKGROUND,
    child: Padding(
    padding: const EdgeInsets.all(15.0),
    child: getTransactionSummary(
    controller: controller,
    payload: payload,
    ),
    ),
    ),
    SpaceVerticalMedium(),
    ...getTransactionInfoCells(controller: controller),
    ],
    );
    }

    Widget successDialogFooterContent() {
    return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
    SvgPicture.asset(
    ImageConstants.home_solid,
    width: 30,
    colorFilter: ColorFilter.mode(PrimaryColor, BlendMode.srcIn),
    ),
    Text(
    'home'.tr,
    style: TextStyle(
    fontSize: Dimensions.FONT_SIZE_LARGE,
    color: PrimaryColor,
    ),
    ),
    SpaceVerticalSmall(),
    ],
    );
    }

    // __________ Fund Transfer Bank Submit : End __________
  }

import 'package:agentapp/services/telemetry.dart';
import 'dart:convert';
import 'dart:developer';

import 'package:agentapp/controller/utility_bill_dynamic_form_controller.dart';
import 'package:agentapp/data/repository/utility_bill_repo.dart';
import 'package:agentapp/factory/utility_bill/interfaces/i_utility_bill.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/fees_and_charges_model.dart';
import 'package:agentapp/models/utility_bill/ub_dynamic_field_model.dart';
import 'package:agentapp/models/utility_bill/ub_info_model.dart';
import 'package:agentapp/models/utility_bill/ub_payload_model.dart';
import 'package:agentapp/models/utility_bill/ub_submit_response_model.dart';
import 'package:agentapp/models/utility_bill/ub_success_payload_model.dart';
import 'package:agentapp/services/utility_bill_service.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../view/commonComponents/custom_dialog.dart';

/// Controller for utility bill page.
///
/// @author: Sayedul Haque Sarker
///
/// @email: sezansarker@gmail.com
class UtilityBillController extends GetxController {
  final UtilityBillRepo _utilityBillRepo;

  /// Get the instance of the controller from anywhere in the app.
  static UtilityBillController get instance =>
      Get.find<UtilityBillController>();

  final UtilityBillService _utilityBillService = UtilityBillService();

  /// The UtilityBill object is created dynamically using the UtilityFactory
  ///
  /// It can be any type of UtilityBill object, such as Insurance, Internet etc.
  final IUtilityBill utilityBill;

  UtilityBillController({
    required this.utilityBill,
    required UtilityBillRepo utilityBillRepo,
  }) : _utilityBillRepo = utilityBillRepo;

  /// _____ Utility Bill List Screen: Start _____

  UbPayloadModel? utilityBillInfo;

  RxList<UbPayloadData> utilityPayloadData = <UbPayloadData>[].obs;

  RxBool isLoading = false.obs;
  RxBool isButtonLoading = false.obs;

  TextEditingController searchTextController = TextEditingController(text: "");
  late UbPayloadData selectedUtilityCompany;

  // _____ Utility Bill List Screen: End _____

  // ____ Utility Bill Dynamic Fields Screen: Start _____

  int selectedBillUserType = BillUserType.Self.index;

  Map<String, dynamic> dynamicInputFieldValues = {};

  /// Flag to check if prepaid widget is present or not.
  ///
  /// For prepaid services like electricity, we need to get the meter with bill amount to fetch bill details.
  ///
  /// But the amount screen is in different stage of the flow.
  ///
  /// For this reason, we are using this field type to make decision that if the field type is "prepaidWidget"
  /// then we will not go from [UbDynamicInputScreen] to [UbInputAmountsScreen] without fetching [fetchUtilityBillDetails].
  ///
  /// When the amount from [UbInputAmountsScreen] is provided, then we will call [fetchUtilityBillDetails] to get the bill details.
  bool isPrepaidWidgetEnabled = false;

  /// Key and Value for prepaid widget field.
  String prepaidWidgetKey = "";

  /// Initialize dynamic input field values based on UtilityBillDynamicFieldModel
  void initializeFieldValues(List<UbDynamicFieldModel> dynamicFields) {
    for (var dynamicField in dynamicFields) {
      dynamicInputFieldValues[dynamicField.name] = "";
    }
  }

  /// Function to update dynamic input field values
  void updateFieldValue(String fieldName, String fieldValue) {
    dynamicInputFieldValues[fieldName] = fieldValue;
  }

  // Function to get field value from dynamic input field values
  dynamic getFieldValue(String fieldName) {
    return dynamicInputFieldValues[fieldName];
  }

  List<UbDynamicFieldModel> fieldList = [];

  // _____ Utility Bill Dynamic Fields Screen: End _____

  // _____ Utility Bill Details Screen: Start _____

  UbInfoModel? utilityBillSummary;

  // _____ Utility Bill Details Screen: End _____

  // _____ Utility Bill Input Amount Screen: Start _____

  TextEditingController inputAmountController = TextEditingController(text: "");
  RxDouble walletBalance = 0.0.obs;

  // _____ Utility Bill Input Amount Screen: End _____

  // _____ Utility Bill Submit Screen: Start _____

  FeesAndChargesModel? feesAndCharges;
  RxBool isPinValid = false.obs;
  UbSubmitResponseModel? submitResponseModel;

  @override
  void onClose() {
    super.onClose();

    isLoading.value = false;
    isButtonLoading.value = false;
    isPinValid.value = false;
    isPrepaidWidgetEnabled = false;

    utilityBillInfo = null;
    utilityBillSummary = null;
    feesAndCharges = null;

    inputAmountController.dispose();
    searchTextController.dispose();

    utilityPayloadData.clear();
    dynamicInputFieldValues.clear();
    fieldList.clear();
  }

  /// Fetch utility bills with payload
  Future<void> fetchUtilityListWithPayload() async {
    try {
      isLoading.value = true;

      Response response = await _utilityBillRepo.fetchUtilityListWithPayload(
        billerCode: utilityBill.billerCode,
      );

      if (response.statusCode == 200 &&
          response.body != null &&
          response.body["data"] != null) {
        utilityBillInfo = UbPayloadModel.fromJson(response.body);

        utilityPayloadData.clear();

        /// Sort utility bills by sequence number
        /// This is commented because currently the API is returning in sorted order.
        // utilityBillInfo!.data.sort((a, b) => a.seq.compareTo(b.seq));

        // Add utility payload data to list
        utilityPayloadData.addAll(utilityBillInfo!.data);
      } else if (response.statusCode != 406 && response.statusCode != 409) {
        log("Error fetching utility bills");
        showErrorDialogMessage(message: getResponseMessage(response));
      }
    } catch (e) {
      showErrorDialogMessage();
    } finally {
      isLoading.value = false;
    }
  }

  /// Filter utility bills by search text
  void filterUtilityBillList() {
    String searchText = searchTextController.text.trim().toLowerCase();

    if (searchText.isEmpty) {
      utilityPayloadData.value = utilityBillInfo!.data;
    } else {
      utilityPayloadData.value = utilityBillInfo!.data.where((
        UbPayloadData utility,
      ) {
        final String billerName = utility.billerName.toLowerCase();
        final String billerCode = utility.billerCode.toLowerCase();

        return billerName.toLowerCase().contains(searchText) ||
            billerCode.toLowerCase().contains(searchText);
      }).toList();
    }
  }

  void updateSelectedBillUserType(int value) {
    selectedBillUserType = value;
    update();
  }

  void onServiceSelected(UbPayloadData utilityCompany) {
    FocusManager.instance.primaryFocus?.unfocus();
    selectedUtilityCompany = utilityCompany;
    isPrepaidWidgetEnabled = false;
    Get.toNamed(RouteHelper.getTrnsUtilityBillDynamicInputScreen());
  }

  /// Method to navigate from the utility bill dynamic input screen to
  /// - the amount input screen if the custom amount is true.
  /// - the confirm screen if the custom amount is not true.
  void onDynamicInputNextButtonPressed() async {
    if (UtilityBillDynamicFormController.instance.formKey.currentState!
        .validate()) {
      FocusManager.instance.primaryFocus?.unfocus();
      utilityBillSummary = null;

      inputAmountController.text = "";

      // Safety net: ensure surcharge always has a valid value before
      // submitting. If the user cleared the field, onChange may not have
      // had a chance to normalise it, so we do it here as well.
      // Currently, it is handled in the onChanged callback of the surcharge field in the [UtilityBillDynamicForm] dynamic form widget.
      if (dynamicInputFieldValues.containsKey("surcharge")) {
        final surcharge = dynamicInputFieldValues["surcharge"];
        if (surcharge == null || (surcharge as String).trim().isEmpty) {
          dynamicInputFieldValues["surcharge"] = "0";
        }
      }

      // If we have prepaid widget, then we will not go to the input amount screen for prepaid services.
      // Instead, we will directly go to the confirm screen.
      if (isPrepaidWidgetEnabled) {
        dynamicInputFieldValues[prepaidWidgetKey] = "";

        await fetchWalletBalance().then(
          (_) =>
              Get.toNamed(RouteHelper.getTrnsUtilityBillInputAmountsScreen()),
        );
      } else {
        await fetchUtilityBillDetails();
      }
    }
  }

  /// Fetch Utility Bill Details
  Future<void> fetchUtilityBillDetails() async {
    try {
      isButtonLoading.value = true;

      /// Checking if selected biller type is self
      /// then update the notification number as current user phone number
      String notificationNumber = "";
      if (selectedBillUserType == BillUserType.Other.index) {
        notificationNumber = dynamicInputFieldValues['notificationNumber'];
      }

      /// Remove notification number from dynamic input field values
      /// as notification number will be added outside of data object
      if (dynamicInputFieldValues.containsKey('notificationNumber')) {
        dynamicInputFieldValues.remove('notificationNumber');
      }

      Response response = await _utilityBillRepo.fetchUtilityBillDetails(
        notificationNumber: notificationNumber,
        billerCode: selectedUtilityCompany.billerCode,
        data: dynamicInputFieldValues,
        serviceName: utilityBill.getServiceNameForRequestApi,
      );

      if (response.statusCode == 200 &&
          response.body != null &&
          response.body["data"] != null) {
        utilityBillSummary = UbInfoModel.fromJson(response.body);

        log("Utility bill summary fetched successfully.");

        Get.toNamed(RouteHelper.getTrnsUtilityBillConfirmScreen());
      } else if (response.statusCode != 406 && response.statusCode != 409) {
        log("Error fetching utility bills details");

        showErrorDialogMessage(message: getResponseMessage(response));
      }
    } catch (e) {
      showErrorDialogMessage();
    } finally {
      isButtonLoading.value = false;
    }
  }

  /// Method to navigate from the utility bill input amount screen to
  /// - the confirm screen if the isPrepaidWidgetEnabled is true.
  /// - sufficient balance (then submit screen) if the isPrepaidWidgetEnabled is false.
  void onInputAmountNextButtonPressed() async {
    isButtonLoading.value = false;

    if (isPrepaidWidgetEnabled) {
      dynamicInputFieldValues[prepaidWidgetKey] = inputAmountController.text;
      await fetchUtilityBillDetails();
    } else {
      await sufficientBalanceCheck();
    }
  }

  /// Check if the user has sufficient balance for the transaction
  ///
  /// If yes, navigate to the submit screen.
  ///
  /// If no, show insufficient balance message.
  Future<void> sufficientBalanceCheck() async {
    try {
      isButtonLoading.value = true;

      Response response = await fetchFeesAndCharges();

      if (response.statusCode == 200 && response.body != null) {
        feesAndCharges = FeesAndChargesModel.fromJson(response.body);

        if (feesAndCharges!.HasSufficientBalance!) {
          log("Fees and Charges fetched successfully.");

          Get.toNamed(RouteHelper.getTrnsUtilityBillSubmitScreen());
        } else {
          showSnackBar(
            message: "insufficient_funds".tr,
            type: SnackbarType.Failed.index,
          );
        }
      } else if (response.statusCode != 406 && response.statusCode != 409) {
        log("Error fetching fees and charges");
        showErrorDialogMessage(message: getResponseMessage(response));
      }
    } catch (e) {
      showErrorDialogMessage();
    } finally {
      isButtonLoading.value = false;
    }
  }

  /// Fetch Fees and Charges
  Future<Response> fetchFeesAndCharges() {
    late final double amount;

    if (selectedUtilityCompany.customAmt) {
      amount = double.parse(inputAmountController.text.trim());
    } else {
      amount = double.parse(utilityBillSummary!.data!.billAmount!.toString());
    }

    return _utilityBillRepo.fetchFeesAndCharges(
      transactionType: selectedUtilityCompany.billerCode,
      amount: amount,
    );
  }

  Future<void> onUbInfoNextButtonPressed() async {
    /// If the custom amount is true && prepaid widget is disabled, then navigate to the amount input screen.
    if (selectedUtilityCompany.customAmt && !isPrepaidWidgetEnabled) {
      /// Reset the input amount controller.
      inputAmountController.text = "";
      isPinValid.value = false;

      await fetchWalletBalance().then((bool success) {
        if (success) {
          Get.toNamed(RouteHelper.getTrnsUtilityBillInputAmountsScreen());
        }
      });
    } else {
      /// If the custom amount is not true, then navigate to the Submit screen.
      sufficientBalanceCheck();
    }
  }

  /// Fetch wallet balance
  Future<bool> fetchWalletBalance() async {
    try {
      isButtonLoading.value = true;

      Response response = await _utilityBillRepo.checkBalance();

      if (response.statusCode == 200 &&
          response.body != null &&
          response.body["currentBalance"] != null) {
        walletBalance.value = double.parse(
          double.parse(response.body["currentBalance"]).toStringAsFixed(2),
        );

        log("Wallet balance: ${walletBalance.value}");
        return true;
      } else if (response.statusCode != 406 && response.statusCode != 409) {
        log("Error fetching wallet balance");

        showSnackBar(
          message: getResponseMessage(response),
          type: SnackbarType.Failed.index,
        );
      }
    } catch (e) {
      showErrorDialogMessage();
    } finally {
      isButtonLoading.value = false;
    }
    return false;
  }

  /// Method to submit the utility bill.
  Future<void> submitUtilityBill({
    required TextEditingController pinCodeController,
  }) async {
    Telemetry.paymentStart('UtilityBill');
    try {
      showProcessingDialog();

      late String trxAmount;
      if (selectedUtilityCompany.customAmt) {
        trxAmount = inputAmountController.text;
      } else {
        trxAmount = utilityBillSummary!.data!.billAmount.toString();
      }

      Map<String, dynamic> data = {
        "trxRefNo": utilityBillSummary!.trxRefNo,
        "isCustomAmount": selectedUtilityCompany.customAmt,
        "trxAmount": trxAmount,
        "serviceCharge": feesAndCharges!.ChargeAmount,
        "pin": base64.encode(utf8.encode(pinCodeController.text)),
      };

      Response response = await _utilityBillRepo.submitUtilityBill(
        serviceName: utilityBill.getServiceNameForRequestApi,
        billerCode: selectedUtilityCompany.billerCode,
        data: data,
      );

      if (Get.isDialogOpen!) {
        Get.back();
      }

      if (response.statusCode == 200 &&
          response.body != null &&
          response.body["data"] != null) {
        log("Utility bill submitted successfully.");

        submitResponseModel = UbSubmitResponseModel.fromJson(response.body);

        UbSuccessPayload payload = UbSuccessPayload(
          message: submitResponseModel!.message!,
          trxRefNo: submitResponseModel!.data!.coreTxCode ?? "",
          txDatetime: submitResponseModel!.data!.txDatetime!,
          charge: feesAndCharges!.ChargeAmount!,
        );

        _utilityBillService.getSuccessDialog(
          controller: this,
          payload: payload,
        );
        Telemetry.paymentResult(
          'UtilityBill',
          success: true,
          amount: double.tryParse(trxAmount),
        );

        print(submitResponseModel!.trxRefNo);
      } else if (response.statusCode != 406 && response.statusCode != 409) {
        Telemetry.paymentResult('UtilityBill', success: false);
        log("Error submitting utility bill");

        showErrorDialogMessage(message: getResponseMessage(response));
      }
    } catch (e) {
      Telemetry.paymentResult('UtilityBill', success: false);
      showErrorDialogMessage();
    } finally {
      pinCodeController.clear();
      isPinValid.value = false;
      update();
    }
  }

  /// Method to navigate back to the dashboard screen.
  void backToDashboard() {
    Get.offAllNamed(RouteHelper.getDashboardRoute());
  }
}

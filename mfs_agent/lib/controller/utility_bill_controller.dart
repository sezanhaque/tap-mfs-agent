import 'dart:convert';
import 'dart:developer';

import 'package:agentapp/controller/utility_bill_dynamic_form_controller.dart';
import 'package:agentapp/data/repository/utility_bill_repo.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/fees_and_charges_model.dart';
import 'package:agentapp/models/utility_bill/utility_bill_dynamic_field_model.dart';
import 'package:agentapp/models/utility_bill/utility_bill_info_model.dart';
import 'package:agentapp/models/utility_bill/utility_bill_payload_model.dart';
import 'package:agentapp/models/utility_bill/utility_bill_submit_response_model.dart';
import 'package:agentapp/models/utility_bill/utility_bill_success_payload_model.dart';
import 'package:agentapp/services/receipt_service.dart';
import 'package:agentapp/services/utility_bill_service.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/date_time_util.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Controller for utility bill page.
///
/// @author: Sayedul Haque Sarker
///
/// @email: sezansarker@gmail.com
class UtilityBillController extends GetxController {
  final UtilityBillRepo _utilityBillRepo;
  final SharedPreferences _sharedPreferences;

  UtilityBillController(
      {required UtilityBillRepo utilityBillRepo,
      required SharedPreferences sharedPreferences})
      : _utilityBillRepo = utilityBillRepo,
        _sharedPreferences = sharedPreferences;

  /// Get the instance of the controller from anywhere in the app.
  static UtilityBillController get instance =>
      Get.find<UtilityBillController>();

  final UtilityBillService _utilityBillService = UtilityBillService();

  /// _____ Utility Bill List Screen: Start _____

  UtilityBillPayloadModel? utilityBillInfo;

  /// Service type
  ///
  /// If it is:
  /// - Insurance,
  /// - Internet,
  ///
  /// so on...
  final int serviceType = int.parse(Get.parameters['type']!);

  RxList<UtilityPayloadData> utilityPayloadData = <UtilityPayloadData>[].obs;

  RxBool isLoading = false.obs;

  RxBool isButtonLoading = false.obs;

  TextEditingController searchTextController =
      new TextEditingController(text: "");
  late UtilityPayloadData selectedUtilityCompany;

  /// _____ Utility Bill List Screen: End _____

  int selectedBillUserType = BillUserType.Self.index;

  /// ____ Utility Bill Dynamic Fields Screen: Start _____

  Map<String, dynamic> dynamicInputFieldValues = {};

  /// Initialize dynamic input field values based on UtilityBillDynamicFieldModel
  void initializeFieldValues(List<UtilityBillDynamicFieldModel> dynamicFields) {
    dynamicFields.forEach((UtilityBillDynamicFieldModel dynamicField) {
      dynamicInputFieldValues[dynamicField.name] = "";
    });
  }

  /// Function to update dynamic input field values
  void updateFieldValue(String fieldName, String fieldValue) {
    dynamicInputFieldValues[fieldName] = fieldValue;
  }

  /// Function to get field value from dynamic input field values
  dynamic getFieldValue(String fieldName) {
    return dynamicInputFieldValues[fieldName];
  }

  List<UtilityBillDynamicFieldModel> fieldList = [];

  /// _____ Utility Bill Dynamic Fields Screen: End _____

  /// _____ Utility Bill Details Screen: Start _____

  UtilityBillInfoModel? utilityBillSummary;

  /// _____ Utility Bill Details Screen: End _____

  /// _____ Utility Bill Input Amount Screen: Start _____

  TextEditingController inputAmountController =
      new TextEditingController(text: "");
  RxDouble walletBalance = 0.0.obs;

  /// _____ Utility Bill Input Amount Screen: End _____

  /// _____ Utility Bill Submit Screen: Start _____

  FeesAndChargesModel? feesAndCharges;
  RxBool isPinValid = false.obs;
  UtilityBillSubmitResponseModel? submitResponseModel;

  /// _____ Utility Bill Submit Screen: Start _____

  /// Map to sync transaction type and service type
  Map<TrnsType, ServiceType> trnsTypeAndServiceTypeMap = {
    TrnsType.Insurance: ServiceType.KGDCL
  };

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onClose() {
    isLoading.value = false;
    isButtonLoading.value = false;
    isPinValid.value = false;

    utilityBillInfo = null;
    utilityBillSummary = null;
    feesAndCharges = null;

    inputAmountController.dispose();
    searchTextController.dispose();

    utilityPayloadData.clear();
    dynamicInputFieldValues.clear();
    fieldList.clear();

    super.onClose();
  }

  /// Fetch utility bills with payload
  Future<void> fetchUtilityListWithPayload() async {
    try {
      isLoading.value = true;

      Response response = await _utilityBillRepo.fetchUtilityListWithPayload();

      if (response.statusCode == 200 &&
          response.body != null &&
          response.body["data"] != null) {
        utilityBillInfo = UtilityBillPayloadModel.fromJson(response.body);

        utilityPayloadData.clear();

        /// Sort utility bills by sequence number
        /// This is commented because currently the API is returning in sorted order.
        // utilityBillInfo!.data.sort((a, b) => a.seq.compareTo(b.seq));

        // Add utility payload data to list
        utilityPayloadData.addAll(utilityBillInfo!.data);
      } else if (response.statusCode != 406 && response.statusCode != 409) {
        log("Error fetching utility bills");
        _utilityBillService.showErrorDialogMessage(
            message: getResponseMessage(response));
      }
    } catch (e) {
      _utilityBillService.showErrorDialogMessage();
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
      utilityPayloadData.value =
          utilityBillInfo!.data.where((UtilityPayloadData utility) {
        final String billerName = utility.billerName.toLowerCase();
        final String billerCode = utility.billerCode.toLowerCase();

        return billerName.toLowerCase().contains(searchText) ||
            billerCode.toLowerCase().contains(searchText);
      }).toList();
    }
  }

  updateSelectedBillUserType(value) {
    selectedBillUserType = value;
    update();
  }

  /// Method to navigate from the utility bill dynamic input screen to
  /// - the amount input screen if the custom amount is true.
  /// - the confirm screen if the custom amount is not true.
  void onDynamicInputNextButtonPressed() async {
    if (UtilityBillDynamicFormController.instance.formKey.currentState!
        .validate()) {
      FocusManager.instance.primaryFocus?.unfocus();
      utilityBillSummary = null;
      await fetchUtilityBillDetails();
    }
  }

  /// Fetch Utility Bill Details
  Future<void> fetchUtilityBillDetails() async {
    try {
      isButtonLoading.value = true;

      /// Checking if selected biller type is self
      /// then update the notification number as current user phone number
      String notificationNumber = "";
      if (selectedBillUserType == BillUserType.Self.index)
        notificationNumber =
            _sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;
      else
        notificationNumber = dynamicInputFieldValues['notificationNumber'];

      /// Remove notification number from dynamic input field values
      /// as notification number will be added outside of data object
      if (dynamicInputFieldValues.containsKey('notificationNumber'))
        dynamicInputFieldValues.remove('notificationNumber');

      Response response = await _utilityBillRepo.fetchUtilityBillDetails(
          notificationNumber: notificationNumber,
          billerCode: selectedUtilityCompany.billerCode,
          data: dynamicInputFieldValues,
          serviceName: _utilityBillService.getServiceNameForRequestApi(
              type: serviceType)!);

      if (response.statusCode == 200 &&
          response.body != null &&
          response.body["data"] != null) {
        utilityBillSummary = UtilityBillInfoModel.fromJson(response.body);

        log("Utility bill summary fetched successfully.");

        Get.toNamed(RouteHelper.getTrnsUtilityBillConfirmScreen());
      } else if (response.statusCode != 406 && response.statusCode != 409) {
        log("Error fetching utility bills details");
        _utilityBillService.showErrorDialogMessage(
            message: getResponseMessage(response));
      }
    } catch (e) {
      _utilityBillService.showErrorDialogMessage();
    } finally {
      isButtonLoading.value = false;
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
        feesAndCharges = new FeesAndChargesModel.fromJson(response.body);

        if (feesAndCharges!.HasSufficientBalance!) {
          log("Fees and Charges fetched successfully.");

          Get.toNamed(RouteHelper.getTrnsUtilityBillSubmitScreen());
        } else {
          showSnackBar(
              message: "insufficient_funds".tr,
              type: SnackbarType.Failed.index);
        }
      } else if (response.statusCode != 406 && response.statusCode != 409) {
        log("Error fetching fees and charges");
        _utilityBillService.showErrorDialogMessage(
            message: getResponseMessage(response));
      }
    } catch (e) {
      _utilityBillService.showErrorDialogMessage();
    } finally {
      isButtonLoading.value = false;
    }
  }

  /// Fetch Fees and Charges
  Future<Response> fetchFeesAndCharges() {
    late final double amount;

    if (selectedUtilityCompany.customAmt)
      amount = double.parse(inputAmountController.text.trim());
    else
      amount = double.parse(utilityBillSummary!.data!.billAmount!.toString());

    return _utilityBillRepo.fetchFeesAndCharges(
        transactionType: selectedUtilityCompany.billerCode, amount: amount);
  }

  /// Method to submit the utility bill.
  Future<void> submitUtilityBill(
      {required TextEditingController pinCodeController}) async {
    try {
      _utilityBillService.getProcessingDialog();

      late String trxAmount;
      if (selectedUtilityCompany.customAmt)
        trxAmount = inputAmountController.text;
      else
        trxAmount = utilityBillSummary!.data!.billAmount.toString();

      Map<String, dynamic> data = {
        "trxRefNo": utilityBillSummary!.trxRefNo,
        "isCustomAmount": selectedUtilityCompany.customAmt,
        "trxAmount": trxAmount,
        "serviceCharge": feesAndCharges!.ChargeAmount,
        "pin": base64.encode(utf8.encode(pinCodeController.text))
      };

      Response response = await _utilityBillRepo.submitUtilityBill(
          serviceName: _utilityBillService.getServiceNameForRequestApi(
              type: serviceType)!,
          billerCode: selectedUtilityCompany.billerCode,
          data: data);

      if (Get.isDialogOpen!) {
        Get.back();
      }

      if (response.statusCode == 200 &&
          response.body != null &&
          response.body["data"] != null) {
        log("Utility bill submitted successfully.");

        submitResponseModel =
            UtilityBillSubmitResponseModel.fromJson(response.body);

        UtilityBillSuccessPayload payload = UtilityBillSuccessPayload(
            message: submitResponseModel!.message!,
            trxRefNo: submitResponseModel!.data!.coreTxCode!,
            txDatetime: submitResponseModel!.data!.txDatetime!,
            charge: feesAndCharges!.ChargeAmount!);

        _utilityBillService.getSuccessDialog(
            controller: this, payload: payload);

        print(submitResponseModel!.trxRefNo);
      } else if (response.statusCode != 406 && response.statusCode != 409) {
        log("Error submitting utility bill");
        _utilityBillService.showErrorDialogMessage(
            message: getResponseMessage(response));
      }
    } catch (e) {
      _utilityBillService.showErrorDialogMessage();
    } finally {
      pinCodeController.clear();
      isPinValid.value = false;
      update();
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
            double.parse(response.body["currentBalance"]).toStringAsFixed(2));

        log("Wallet balance: ${walletBalance.value}");
        return true;
      } else if (response.statusCode != 406 && response.statusCode != 409) {
        log("Error fetching wallet balance");

        showSnackBar(
            message: getResponseMessage(response),
            type: SnackbarType.Failed.index);
      }
    } catch (e) {
    } finally {
      isButtonLoading.value = false;
    }
    return false;
  }

  /// Method to navigate back to the dashboard screen.
  void backToDashboard() {
    Get.offAllNamed(RouteHelper.getDashboardRoute());
  }
}

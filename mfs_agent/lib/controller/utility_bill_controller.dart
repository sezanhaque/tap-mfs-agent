import 'dart:convert';

import 'package:agentapp/controller/utility_bill_dynamic_form_controller.dart';
import 'package:agentapp/data/repository/utility_bill_repo.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/models/utility_bill/utility_bill_dynamic_field_model.dart';
import 'package:agentapp/models/utility_bill/utility_bill_info_model.dart';
import 'package:agentapp/models/utility_bill/utility_bill_payload_model.dart';
import 'package:agentapp/services/utility_bill_service.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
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
  TextEditingController searchTextController = TextEditingController(text: "");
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

  TextEditingController inputAmountController = TextEditingController();
  double walletBalance = 0.0;

  /// _____ Utility Bill Input Amount Screen: End _____

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onClose() {
    super.onClose();
  }

  /// Fetch utility bills with payload
  Future<void> fetchUtilityListWithPayload() async {
    try {
      isLoading(true);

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
        print("Error fetching utility bills");
        showErrorDialogMessage(message: getResponseMessage(response));
      }
    } catch (e) {
      print(e);
      showErrorDialogMessage();
    } finally {
      isLoading(false);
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

  /// Fetch Utility Bill Details
  Future<void> fetchUtilityBillDetails() async {
    try {
      isLoading(true);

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
          serviceName: UtilityBillService.getServiceNameForFetchBill(
              type: serviceType)!);

      if (response.statusCode == 200 && response.body != null) {
        utilityBillSummary = UtilityBillInfoModel.fromJson(response.body);
      } else if (response.statusCode != 406 && response.statusCode != 409) {
        print("Error fetching utility bills details");
        showErrorDialogMessage(message: getResponseMessage(response));
      }
    } catch (e) {
      showErrorDialogMessage();
    } finally {
      isLoading(false);
    }
  }

  /// Method to navigate from the utility bill dynamic input screen to
  /// - the amount input screen if the custom amount is true.
  /// - the confirm screen if the custom amount is not true.
  void onDynamicInputNextButtonPressed() {
    if (UtilityBillDynamicFormController.instance.formKey.currentState!
        .validate()) {
      FocusManager.instance.primaryFocus?.unfocus();
      Get.toNamed(RouteHelper.getTrnsUtilityBillConfirmScreen(serviceType));
    }
  }
}

/// Show error dialog message
void showErrorDialogMessage(
    {String? message,
    bool isError = true,
    Function? footerWidgetOnTap,
    Function? onClose}) {
  showMessageDialog(
      isError: isError,
      isDismissible: true,
      onClose: onClose ??
          () {
            Get.back();
          },
      bodyContent: Text(message ?? 'something_went_wrong'.tr,
          textAlign: TextAlign.center),
      footerContent: Text(
        'back'.tr,
        style: TextStyle(
            fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
      ),
      footerBgColor: ErrorColor,
      footerWidgetOnTap: footerWidgetOnTap ??
          () {
            Get.back();
          });
}

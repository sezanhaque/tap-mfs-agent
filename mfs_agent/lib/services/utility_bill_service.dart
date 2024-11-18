import 'package:agentapp/controller/utility_bill_controller.dart';
import 'package:agentapp/controller/utility_bill_dynamic_form_controller.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

/// Class to handle utility bill related operations.
///
/// This class is a singleton class.
///
/// It provides methods to get (based on the transaction type):
/// - App bar title
/// - Search bar header name
/// - Search bar hint text
/// - Header name
/// - Utility bill information title
/// - Utility bill information footer button text
/// - on utility bill info next button pressed
///
/// @author: Sayedul Haque Sarker
///
/// @email: sezansarker@gmail.com
class UtilityBillService {
  /// Singleton instance of UtilityBillService.
  static final UtilityBillService _instance = UtilityBillService._internal();
  UtilityBillService._internal();

  /// Method to get the instance of UtilityBillService.
  factory UtilityBillService() {
    return _instance;
  }

  /// Method to get the app bar title based on the transaction type.
  static String getAppBarTitle(
      {required int type, String overWriteTitle = "utility_bill"}) {
    if (type == TrnsType.Insurance.index) return "insurance_payment".tr;

    return overWriteTitle.tr;
  }

  /// Method to get the search bar header name based on the transaction type.
  static String getSearchBarHeaderName(
      {required int type, String overWriteName = "utility_bill"}) {
    if (type == TrnsType.Insurance.index)
      return "search_insurance_company_name".tr;

    return overWriteName.tr;
  }

  /// Method to get search bar hint text based on the transaction type.
  static String getSearchBarHintText(
      {required int type, String overWriteName = ""}) {
    if (type == TrnsType.Insurance.index)
      return "insurance_company_name_hint".tr;

    return overWriteName.tr;
  }

  /// Method to get header name based on the transaction type.
  static String getHeaderName(
      {required int type, String overWriteName = "utility_bill"}) {
    if (type == TrnsType.Insurance.index) return "all_insurance_companies".tr;

    return overWriteName.tr;
  }

  /// Method to navigate from the utility bill dynamic input screen to
  /// - the amount input screen if the custom amount is true.
  /// - the confirm screen if the custom amount is not true.
  static void onDynamicInputNextButtonPressed(
      UtilityBillController _controller) {
    if (UtilityBillDynamicFormController.instance.formKey.currentState!
        .validate()) {
      FocusManager.instance.primaryFocus?.unfocus();
      // Get.toNamed(RouteHelper.getTrnsUtilityBillInputAmountsScreen(
      //     int.parse(Get.parameters['type']!)));

      /// If the custom amount is true, then navigate to the amount input screen.
      if (_controller.selectedUtilityCompany.customAmt) {
        /// Reset the input amount controller.
        _controller.inputAmountController.text = "";

        Get.toNamed(RouteHelper.getTrnsUtilityBillInputAmountsScreen(
            _controller.serviceType));
      } else {
        /// If the custom amount is not true, then navigate to the confirm screen.
        Get.toNamed(RouteHelper.getTrnsUtilityBillConfirmScreen(
            _controller.serviceType));
      }
    }
  }

  /// Method to get the service name for fetching the bill.
  static String? getServiceNameForFetchBill({required int type}) {
    if (type == TrnsType.Insurance.index) return "/insurance";
    return null;
  }

  /// Method to get the utility bill information title.
  static String getUtilityBillInfoTitle(
      {required int type, String overWriteTitle = "billing_information"}) {
    if (type == TrnsType.Insurance.index) return "billing_information".tr;

    return overWriteTitle.tr;
  }

  /// Method to get the utility bill information footer button text.
  ///
  /// If the shouldGoToInputAmountsScreen is true, then the button text will be "next".
  ///
  /// We will decide this from customAmt value of the selected utility company.
  static String getConfirmScreenFooterButtonText(
      {required int type,
      required bool shouldGoToInputAmountsScreen,
      String overWriteTitle = "pay_bill"}) {
    if (type == TrnsType.Insurance.index) {
      if (shouldGoToInputAmountsScreen)
        return "next".tr;
      else
        return "pay_bill".tr;
    }

    return overWriteTitle.tr;
  }

  /// Method to get the input amounts footer button text.
  static String getInputAmountsFooterButtonText(
      {required int type, String overWriteTitle = "pay_bill"}) {
    if (type == TrnsType.Insurance.index) return "pay_bill".tr;

    return overWriteTitle.tr;
  }

  /// on utility bill info next button pressed
  static Future<void> onUtilityBillInfoNextButtonPressed(
      UtilityBillController _controller) async {
    /// If the custom amount is true, then navigate to the amount input screen.
    if (_controller.selectedUtilityCompany.customAmt) {
      /// Reset the input amount controller.
      _controller.inputAmountController.text = "";

      Get.toNamed(RouteHelper.getTrnsUtilityBillInputAmountsScreen(
          _controller.serviceType));
    } else {
      /// If the custom amount is not true, then navigate to the Submit screen.
      Get.toNamed(RouteHelper.getTrnsSubmitScreen(_controller.serviceType));
    }
  }

  /// Method to get the input amounts based on the transaction type.
  static List<int> getInputAmounts({
    required int type,
  }) {
    if (type == TrnsType.DESCOPrePaid.index)
      return [200, 500, 1000, 2000];
    else if (type == TrnsType.B2BREFUND.index) return [500, 800, 2500, 5000];
    return [100, 200, 1000, 5000];
  }

  /// Method to shift the cursor to the left of the text controller.
  static void shiftCursorToLeft(TextEditingController textController) {
    textController.selection = TextSelection.fromPosition(
        TextPosition(offset: textController.text.length));
  }

  /// Method to go to the submit screen from the input amount screen.
  static void onInputScreenToSubmitScreen({required int type}) {
    Get.toNamed(RouteHelper.getTrnsSubmitScreen(type));
  }
}

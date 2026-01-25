// ignore_for_file: constant_identifier_names, camel_case_types

import 'package:agentapp/controller/utility_bill_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/fees_and_charges_model.dart';
import 'package:agentapp/models/utility_bill/ub_info_model.dart';
import 'package:agentapp/models/utility_bill/ub_success_payload_model.dart';
import 'package:agentapp/services/receipt_service.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/card.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:agentapp/view/commonComponents/custom_download_button.dart';
import 'package:agentapp/view/commonComponents/info_cell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

/// Enum for Utility Bill Type
enum UTILITY_BILL_TYPE { INSURANCE, INTERNET, GAS, GOVT, WATER, ELECTRICITY }

extension ParseToString on UTILITY_BILL_TYPE {
  /// Extension method for Field Types to get the name of the enum value.
  String toShortString() {
    return toString().split('.').last;
  }
}

/// Enum value for Dynamic Utility Bill generated Field Types.
enum UTILITY_BILL_FIELD_TYPES {
  text,
  select,
  noficationWidget,

  /// For prepaid services like electricity, we need to get the meter with bill amount to fetch bill details.
  ///
  /// But the amount screen is in different stage of the flow.
  ///
  /// For this reason, we are using this field type to make decision that if the field type is "prepaidWidget"
  /// then we will not go from [UbDynamicInputScreen] to [UbInputAmountsScreen] without fetching [fetchUtilityBillDetails].
  ///
  /// When the amount from [UbInputAmountsScreen] is provided, then we will call [fetchUtilityBillDetails] to get the bill details.
  prepaidWidget,
}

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
///
/// @author: Sayedul Haque Sarker, [sezansarker@gmail.com]
class UtilityBillService {
  /// Singleton instance of UtilityBillService.
  static final UtilityBillService _instance = UtilityBillService._internal();
  UtilityBillService._internal();

  /// Method to get the instance of UtilityBillService.
  factory UtilityBillService() {
    return _instance;
  }

  /// Map of Utility Bill Services with the service code as key and the enum value as value.
  ///
  /// We're using by string key because our services could be in different languages.
  ///
  /// So, we need to check them by their string key.
  static final Map<String, UTILITY_BILL_TYPE> _services = {
    "INSURANCE": UTILITY_BILL_TYPE.INSURANCE,
    "Internet": UTILITY_BILL_TYPE.INTERNET,
    "ইন্টারনেট": UTILITY_BILL_TYPE.INTERNET,
    "Gas": UTILITY_BILL_TYPE.GAS,
    "গ্যাস": UTILITY_BILL_TYPE.GAS,
    "GOVT": UTILITY_BILL_TYPE.GOVT,
    "Water": UTILITY_BILL_TYPE.WATER,
    "পানি": UTILITY_BILL_TYPE.WATER,
    "Electricity": UTILITY_BILL_TYPE.ELECTRICITY,
    "বিদ্যুৎ": UTILITY_BILL_TYPE.ELECTRICITY,
  };

  /// Method to check if a service Key is implemented.
  static bool isServiceKeyImplemented(String service) {
    return _services.containsKey(service);
  }

  /// Method to check if a UTILITY_BILL_TYPE Value is implemented.
  static bool isServiceValueImplemented(UTILITY_BILL_TYPE value) {
    return _services.containsValue(value);
  }

  /// Method to get the service code by enum ServiceType key.
  static UTILITY_BILL_TYPE? getServiceCode(String service) {
    return _services[service];
  }

  /// Method to get utility bill type by service code.
  ///
  /// Returns false if the value is not found in the map.
  ///
  /// We're using this method to check if the service code is implemented or not.
  static dynamic getUtilityBillTypeIfImplemented(String value) {
    try {
      // Check if the value exists in the map and return the corresponding key
      return _services.entries.firstWhere((entry) => entry.key == value).value;
    } catch (e) {
      // If no match is found, return false
      return null;
    }
  }

  Future<void> onUbInfoNextButtonPressed(
    UtilityBillController controller,
  ) async {
    /// If the custom amount is true, then navigate to the amount input screen.
    if (controller.selectedUtilityCompany.customAmt) {
      /// Reset the input amount controller.
      controller.inputAmountController.text = "";
      controller.isPinValid.value = false;

      await controller.fetchWalletBalance().then((bool success) {
        if (success) {
          Get.toNamed(RouteHelper.getTrnsUtilityBillInputAmountsScreen());
        }
      });
    } else {
      /// If the custom amount is not true, then navigate to the Submit screen.
      controller.sufficientBalanceCheck();
    }
  }

  /// Method to shift the cursor to the left of the text controller.
  void shiftCursorToLeft(TextEditingController textController) {
    textController.selection = TextSelection.fromPosition(
      TextPosition(offset: textController.text.length),
    );
  }

  /// Method to show message dialog.
  void getProcessingDialog({String message = "processing"}) {
    Get.dialog(
      PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) => () async {
          if (didPop) {
            return;
          }
        },
        child: AppDialog(
          isDismissible: false,
          child: Center(
            child: (Column(
              children: [
                Container(
                  height: 83,
                  width: 83,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    // shape: BoxShape.circle,
                    borderRadius: BorderRadius.all(Radius.circular(100)),
                    border: Border.all(width: 4, color: PrimaryColor),
                  ),
                  child: Center(child: CircularProgressIndicator()),
                ),
                SpaceVerticalMedium(),
                Text(message.tr),
                SpaceVerticalMedium(),
              ],
            )),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  /// Show error dialog message
  void showErrorDialogMessage({
    String? message,
    bool isError = true,
    Function? footerWidgetOnTap,
    Function? onClose,
    bool isDismissible = true,
  }) {
    showMessageDialog(
      isError: isError,
      isDismissible: isDismissible,
      onClose:
          onClose ??
          () {
            Get.back();
          },
      bodyContent: Text(
        message ?? 'something_went_wrong'.tr,
        textAlign: TextAlign.center,
      ),
      footerContent: Text(
        'back'.tr,
        style: TextStyle(
          fontSize: Dimensions.FONT_SIZE_LARGE,
          color: BtnTextColor,
        ),
      ),
      footerBgColor: ErrorColor,
      footerWidgetOnTap:
          footerWidgetOnTap ??
          () {
            Get.back();
          },
    );
  }

  void backToDashboard() {
    Get.offAllNamed(RouteHelper.getDashboardRoute());
  }

  /// List of widgets to display the information cells in the Submit screen & Success Dialog.
  List<Widget> getInfoCells({
    required FeesAndChargesModel feesAndCharges,
    UbSuccessPayload? payload,
  }) {
    return [
      payload != null
          ? Row(
              children: [
                InfoCell(
                  title: "transaction_number".tr,
                  text: payload.trxRefNo,
                  enableCopy: true,
                ),
                SpaceHorizontalMedium(),
                InfoCell(title: "date".tr, text: payload.txDatetime),
              ],
            )
          : SizedBox.shrink(),
      Row(
        children: [
          InfoCell(
            title: "amount".tr,
            text: "৳ ${feesAndCharges.Amount!.toStringAsFixed(2)}",
          ),
          SpaceHorizontalMedium(),
          InfoCell(
            title: "commission".tr,
            text: "৳ ${feesAndCharges.CommissionAmount!.toStringAsFixed(2)}",
          ),
        ],
      ),
      Row(
        children: [
          InfoCell(
            title: "charge".tr,
            text: "৳ ${feesAndCharges.ChargeAmount!.toStringAsFixed(2)}",
          ),
          SpaceHorizontalMedium(),
          InfoCell(
            title: "net_amount".tr,
            text: "৳ ${feesAndCharges.TotalPayable!.toStringAsFixed(2)}",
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
              "${"new_balance".tr} ৳ ${feesAndCharges.NewBalance!.toStringAsFixed(2)}",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
            ),
          ),
        ),
      ),
    ];
  }

  /// Widget to display the transaction summary in the Submit screen & Success Dialog.
  Widget getTransactionSummary({
    required UtilityBillController controller,
    UbSuccessPayload? payload,
  }) {
    bool enableDownloadButton = false;
    String? serviceCode;

    if (payload != null) {
      /**
       * We have commented out the code below because we are not using this method right now.
       * We will use this method if we have different biller code and different service code for each biller.
       * 
       * Here, we are mapping the dynamic utility bill service code to the dynamic receipt service code so that if this scenario happens in the future,
       * we can easily map the biller code to the service code.
       */
      // serviceCode = ReceiptService.getServiceTypeFromUtilityMap(
      //     controller.utilityBill.type,
      //     controller.selectedUtilityCompany.billerCode);

      // if (serviceCode is String) {
      //   enableDownloadButton = true;
      // }

      /**
       * Here, for simple solution, we are assuming that 
       * the dynamic utility bill service biller code is same as Dynamic Receipt service code.
       * So, we are checking if the biller code is implemented or not.
       * If it is implemented, then we enable the download button.
       */
      if (ReceiptService.isServiceValueImplemented(
        controller.selectedUtilityCompany.billerCode,
      )) {
        enableDownloadButton = true;
        serviceCode = controller.selectedUtilityCompany.billerCode;
      }
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          flex: 1,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...controller.utilityBillSummary!.data!.headerPayload.map((
                  UbInfoPayload item,
                ) {
                  return Text(
                    "${item.label}: ${item.value}",
                    style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_SMALL,
                      color: item.sl == 1 ? PrimaryColor : Colors.black,
                    ),
                  );
                }),
              ],
            ),
          ),
        ),

        /// Download Receipt Button
        payload != null && enableDownloadButton
            ? CustomDownloadButton(
                text: 'download_receipt'.tr.toUpperCase(),
                onPressed: () => onDownloadReceiptButtonPressed(
                  serviceCode: serviceCode!,
                  trxRefNo: payload.trxRefNo,
                ),
              )
            : SizedBox.shrink(),
      ],
    );
  }

  /// Method to navigate to the Receipt Details screen.
  ///
  /// @param serviceCode The service code of the receipt.
  /// @param trxRefNo The transaction reference number.
  void onDownloadReceiptButtonPressed({
    required String serviceCode,
    required String trxRefNo,
  }) {
    Get.toNamed(
      RouteHelper.getReceiptDetailsRoute(),
      arguments: [
        {"transactionId": trxRefNo},
        {"transactionType": serviceCode},
      ],
      preventDuplicates: false,
    );
  }

  /// Method to show success dialog.
  void getSuccessDialog({
    required UtilityBillController controller,
    UbSuccessPayload? payload,
  }) {
    String descText = controller.utilityBill.successDialogDescriptionText;

    showMessageDialog(
      canPop: false,
      onClose: backToDashboard,
      isDismissible: false,
      isError: false,
      isTrnsactionSuccess: true,
      bodyContent: Column(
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
                  text: "৳ ${controller.utilityBillSummary!.data!.billAmount}",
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
          ...getInfoCells(
            feesAndCharges: controller.feesAndCharges!,
            payload: payload,
          ),
        ],
      ),
      footerContent: Column(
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
      ),
      // footerBgColor: PrimaryColor,
      footerWidgetOnTap: backToDashboard,
    );
  }
}

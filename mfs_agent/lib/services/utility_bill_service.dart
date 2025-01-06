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
enum UTILITY_BILL_TYPE { INSURANCE, INTERNET, GAS, GOVT }

extension ParseToString on UTILITY_BILL_TYPE {
  /// Extension method for Field Types to get the name of the enum value.
  String toShortString() {
    return this.toString().split('.').last;
  }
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

  Future<void> onUbInfoNextButtonPressed(
      UtilityBillController _controller) async {
    /// If the custom amount is true, then navigate to the amount input screen.
    if (_controller.selectedUtilityCompany.customAmt) {
      /// Reset the input amount controller.
      _controller.inputAmountController.text = "";
      _controller.isPinValid.value = false;

      await _controller.fetchWalletBalance().then((bool success) {
        if (success)
          Get.toNamed(RouteHelper.getTrnsUtilityBillInputAmountsScreen());
      });
    } else {
      /// If the custom amount is not true, then navigate to the Submit screen.
      _controller.sufficientBalanceCheck();
    }
  }

  /// Method to shift the cursor to the left of the text controller.
  shiftCursorToLeft(TextEditingController textController) {
    textController.selection = TextSelection.fromPosition(
        TextPosition(offset: textController.text.length));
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
                        border: Border.all(width: 4, color: PrimaryColor)),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  SpaceVerticalMedium(),
                  Text("${'$message'.tr}"),
                  SpaceVerticalMedium(),
                ],
              )),
            ),
          ),
        ),
        barrierDismissible: false);
  }

  /// Show error dialog message
  void showErrorDialogMessage(
      {String? message,
      bool isError = true,
      Function? footerWidgetOnTap,
      Function? onClose,
      bool isDismissible = true}) {
    showMessageDialog(
        isError: isError,
        isDismissible: isDismissible,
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

  /// List of widgets to display the information cells in the Submit screen & Success Dialog.
  List<Widget> getInfoCells(
      {required FeesAndChargesModel feesAndCharges,
      UbSuccessPayload? payload}) {
    return [
      payload != null
          ? Row(
              children: [
                InfoCell(
                    title: "transaction_number".tr,
                    text: "${payload.trxRefNo}",
                    enableCopy: true),
                SpaceHorizontalMedium(),
                InfoCell(title: "date".tr, text: payload.txDatetime),
              ],
            )
          : SizedBox.shrink(),
      Row(
        children: [
          InfoCell(
              title: "amount".tr,
              text: "৳ ${feesAndCharges.Amount!.toStringAsFixed(2)}"),
          SpaceHorizontalMedium(),
          InfoCell(
              title: "commission".tr,
              text: "৳ ${feesAndCharges.CommissionAmount!.toStringAsFixed(2)}"),
        ],
      ),
      Row(
        children: [
          InfoCell(
              title: "charge".tr,
              text: "৳ ${feesAndCharges.ChargeAmount!.toStringAsFixed(2)}"),
          SpaceHorizontalMedium(),
          InfoCell(
              title: "net_amount".tr,
              text: "৳ ${feesAndCharges.TotalPayable!.toStringAsFixed(2)}"),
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
              "new_balance".tr +
                  " ৳ ${feesAndCharges.NewBalance!.toStringAsFixed(2)}",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
            ),
          ),
        ),
      ),
    ];
  }

  /// Widget to display the transaction summary in the Submit screen & Success Dialog.
  Widget getTransactionSummary(
      {required UtilityBillController controller, UbSuccessPayload? payload}) {
    bool enableDownloadButton = false;
    String? serviceCode;

    if (payload != null) {
      serviceCode = ReceiptService.getServiceTypeFromUtilityMap(
          controller.utilityBill.type,
          controller.selectedUtilityCompany.billerCode);

      if (serviceCode is String) {
        enableDownloadButton = true;
      }
    }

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
                ...controller.utilityBillSummary!.data!.headerPayload
                    .map((UbInfoPayload item) {
                  return Text(
                    "${item.label}: ${item.value}",
                    style: TextStyle(
                        fontSize: Dimensions.FONT_SIZE_SMALL,
                        color: item.sl == 1 ? PrimaryColor : Colors.black),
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
                onPressed: () {
                  Get.toNamed(RouteHelper.getReceiptDetailsRoute(),
                      arguments: [
                        {"transactionId": payload.trxRefNo},
                        {
                          "transactionType": serviceCode,
                        }
                      ],
                      preventDuplicates: false);
                },
              )
            : SizedBox.shrink(),
      ],
    );
  }

  /// Method to show success dialog.
  void getSuccessDialog(
      {required UtilityBillController controller, UbSuccessPayload? payload}) {
    String descText = controller.utilityBill.successDialogDescriptionText;

    showMessageDialog(
        canPop: false,
        onClose: controller.backToDashboard,
        isDismissible: false,
        isError: false,
        isTrnsactionSuccess: true,
        bodyContent: Column(
          children: [
            Text(
              "congratulations".tr,
              style: TextStyle(
                  color: PrimaryColor,
                  fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE + 2),
            ),
            SpaceVerticalMedium(),
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: TextStyle(color: Colors.black),
                children: <TextSpan>[
                  TextSpan(
                      text:
                          "৳ ${controller.utilityBillSummary!.data!.billAmount}",
                      style: TextStyle(color: PrimaryColor)),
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
                    controller: controller, payload: payload),
              ),
            ),
            SpaceVerticalMedium(),
            ...getInfoCells(
                feesAndCharges: controller.feesAndCharges!, payload: payload),
          ],
        ),
        footerContent: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              ImageConstants.home_solid,
              width: 30,
              color: PrimaryColor,
            ),
            Text(
              'home'.tr,
              style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_LARGE, color: PrimaryColor),
            ),
            SpaceVerticalSmall()
          ],
        ),
        // footerBgColor: PrimaryColor,
        footerWidgetOnTap: controller.backToDashboard);
  }
}

import 'package:agentapp/controller/utility_bill_controller.dart';
import 'package:agentapp/controller/utility_bill_dynamic_form_controller.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/fees_and_charges_model.dart';
import 'package:agentapp/models/utility_bill/utility_bill_success_payload_model.dart';
import 'package:agentapp/services/receipt_service.dart';
import 'package:agentapp/util/date_time_util.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/card.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:agentapp/view/commonComponents/custom_download_button.dart';
import 'package:agentapp/view/commonComponents/info_cell.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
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

        Get.toNamed(RouteHelper.getTrnsUtilityBillInputAmountsScreen());
      } else {
        /// If the custom amount is not true, then navigate to the confirm screen.
        Get.toNamed(RouteHelper.getTrnsUtilityBillConfirmScreen());
      }
    }
  }

  /// Method to get the service name for requesting the api based on the transaction type.
  static String? getServiceNameForRequestApi({required int type}) {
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
      _controller.isPinValid.value = false;

      Get.toNamed(RouteHelper.getTrnsUtilityBillInputAmountsScreen());
    } else {
      /// If the custom amount is not true, then navigate to the Submit screen.
      _controller.sufficientBalanceCheck();
      // Get.toNamed(RouteHelper.getTrnsSubmitScreen(_controller.serviceType));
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
  static void onInputScreenToSubmitScreen() {
    Get.toNamed(RouteHelper.getTrnsUtilityBillInputAmountsScreen());
  }

  /// Method to show message dialog.
  static void getProcessingDialog({String message = "processing"}) {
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
  static void showErrorDialogMessage(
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

  /// Get success dialog description text
  ///
  /// It will show in the Success Dialog of Utility Bill Payment.
  String getSuccessDialogDescriptionText(
      {required int serviceType,
      String descText = "transferred_successfully"}) {
    if (serviceType == TrnsType.Insurance.index)
      descText = "${'insurance'.tr} ${'payment_collected_successfully'.tr}";

    return descText.tr;
  }

  /// Widget to display the transaction summary in the Submit screen & Success Dialog.
  Widget getTransactionSummary(
      {required UtilityBillController controller,
      UtilityBillSuccessPayload? payload}) {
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
                  "To: ${controller.selectedUtilityCompany.billerName}",
                  style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_SMALL,
                      color: PrimaryColor),
                ),
                Text(
                  "Biller Number: ",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
              ],
            ),
          ),
        ),

        /// Download Receipt Button
        // TODO: Add Condition to render this button only when this is enable for the selected utility company.
        payload != null
            ? CustomDownloadButton(
                text: 'download_receipt'.tr.toUpperCase(),
                onPressed: () {
                  Get.toNamed(RouteHelper.getReceiptDetailsRoute(),
                      arguments: [
                        {"transactionId": payload.trxRefNo},
                        {
                          "transactionType": ReceiptService.getServiceCode(
                              ServiceType.School_Payment)
                        }
                      ],
                      preventDuplicates: false);
                },
              )
            : SizedBox.shrink(),
      ],
    );
  }

  /// List of widgets to display the information cells in the Submit screen & Success Dialog.
  List<Widget> getInfoCells(
      {required FeesAndChargesModel feesAndCharges,
      UtilityBillSuccessPayload? payload}) {
    return [
      payload != null
          ? Row(
              children: [
                InfoCell(
                    title: "transaction_number".tr,
                    text: "${payload.trxRefNo}",
                    enableCopy: true),
                SpaceHorizontalMedium(),
                InfoCell(
                    title: "date".tr,
                    text: DateTimeUtil.getCurrentDateTime(
                        date: DateTime.now(),
                        format: DateTimeUtil.DATE_TIME_FORMAT_1)),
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

  /// Method to show success dialog.
  void getSuccessDialog(
      {required UtilityBillController controller,
      UtilityBillSuccessPayload? payload}) {
    String descText =
        getSuccessDialogDescriptionText(serviceType: controller.serviceType);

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

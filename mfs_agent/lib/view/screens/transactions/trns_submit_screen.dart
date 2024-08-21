import 'package:agentapp/controller/trns_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/dynamic_response_payload.dart';
import 'package:agentapp/models/fees_and_charges_model.dart';
import 'package:agentapp/services/receipt_service.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/date_time_util.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/clonedWidgets/slide_to_confirm.dart';
import 'package:agentapp/view/commonComponents/card.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:agentapp/view/commonComponents/info_cell.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class TrnsSubmitScreen extends StatelessWidget {
  TextEditingController pinCodeController = new TextEditingController(text: "");
  FeesAndChargesModel feesAndCharges = new FeesAndChargesModel();

  String successMessage = '';
  Widget getTransactionSummary(controller, [payload]) {
    if ((int.parse(Get.parameters['trnsType']) == TrnsType.NIDFees.index)) {
      return getNidTransactionSummary(controller);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.CashIn.index)) {
      return getCashInTransactionSummary(controller);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.Institution.index)) {
      // return getInstitutionTransactionSummary(controller);
      return getInstitutionDynamicTransactionSummary(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.Insurance.index)) {
      return getInsuranceTransactionSummary(controller);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DPDCPostPaid.index)) {
      return getDPDCPostPaidSummary(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DPDCPrePaid.index)) {
      return getDPDCPrePaidSummary(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DESCOPrePaid.index)) {
      return getDESCOPrePaidSummary(controller);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DESCOPostPaid.index)) {
      return getDESCOPostPaidSummary(controller);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.B2BREFUND.index)) {
      return getB2bRefundSummary(controller);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.REBPrepaid.index)) {
      return getREBPrepaidSummary(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.REBPostpaid.index)) {
      return getREBPPostPaidSummary(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.MerchantPayment.index)) {
      return getMerchantPaymentTransactionSummary(controller);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.NESCOPrepaid.index)) {
      return getNESCOPrePaidSummary(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.NESCOPostpaid.index)) {
      return getNESCOPostPaidSummary(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
            TrnsType.WASADE.index) ||
        (int.parse(Get.parameters['trnsType']) == TrnsType.WASAKE.index) ||
        (int.parse(Get.parameters['trnsType']) == TrnsType.BAKHRE.index) ||
        (int.parse(Get.parameters['trnsType']) == TrnsType.WZPDCE.index) ||
        (int.parse(Get.parameters['trnsType']) == TrnsType.JALGE.index) ||
        (int.parse(Get.parameters['trnsType']) == TrnsType.KGDCL.index) ||
        (int.parse(Get.parameters['trnsType']) == TrnsType.PASGE.index) ||
        (int.parse(Get.parameters['trnsType']) == TrnsType.LNTXE.index)) {
      return getEkPaySummary(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.BPDBPR.index)) {
      return getBPDBSummary(controller, payload);
    }
  }

  List<Widget> getTransactionAmountInfoCells(
      {TrnsController controller, payload = null}) {
    if ((int.parse(Get.parameters['trnsType']) == TrnsType.NIDFees.index)) {
      return getTransactionInfoCells(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.CashIn.index)) {
      return getTransactionInfoCells(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.Insurance.index)) {
      return getTransactionInfoCells(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DPDCPostPaid.index)) {
      return getDPDCPostPaidTransactionInfoCells(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DPDCPrePaid.index)) {
      return getDPDCPrepaidTransactionInfoCells(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DESCOPrePaid.index)) {
      return getTransactionInfoCells(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DESCOPostPaid.index)) {
      return getTransactionInfoCells(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.B2BREFUND.index)) {
      return getTransactionInfoCells(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.Institution.index)) {
      // return [Text(successMessage)];
      return getDynamicInstitutionTransactionInfoCells(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.REBPrepaid.index)) {
      return getTransactionInfoCells(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.REBPostpaid.index)) {
      return getREBPostpaidTransactionInfoCells(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.MerchantPayment.index)) {
      return getTransactionInfoCells(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.NESCOPostpaid.index)) {
      return getTransactionInfoCells(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.NESCOPrepaid.index)) {
      return getTransactionInfoCells(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
            TrnsType.WASADE.index) ||
        (int.parse(Get.parameters['trnsType']) == TrnsType.WASAKE.index) ||
        (int.parse(Get.parameters['trnsType']) == TrnsType.BAKHRE.index) ||
        (int.parse(Get.parameters['trnsType']) == TrnsType.WZPDCE.index) ||
        (int.parse(Get.parameters['trnsType']) == TrnsType.JALGE.index) ||
        (int.parse(Get.parameters['trnsType']) == TrnsType.KGDCL.index) ||
        (int.parse(Get.parameters['trnsType']) == TrnsType.PASGE.index) ||
        (int.parse(Get.parameters['trnsType']) == TrnsType.LNTXE.index)) {
      return getTransactionInfoCells(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.BPDBPR.index)) {
      return getBPDBPRTransactionInfoCells(controller, payload);
    } else
      return [SizedBox.shrink()];
  }

  List<Widget> getTransactionInfoCells(TrnsController controller, payload) {
    return [
      payload != null
          ? Row(
              children: [
                InfoCell(
                    title: "transaction_number".tr,
                    text: "${payload['trxId']}",
                    enableCopy: true),
                SpaceHorizontalMedium(),
                InfoCell(
                    title: "date".tr,
                    text: DateTimeUtil.getCurrentDateTime(
                        date: DateTime.now(),
                        format: DateTimeUtil.DATE_TIME_FORMAT_1)),
                // text: DateFormat("hh:mm").format(DateTime.now())),
              ],
            )
          : SizedBox.shrink(),
      Row(
        children: [
          InfoCell(
              title: "amount".tr,
              text: "৳ ${feesAndCharges.Amount.toStringAsFixed(2)}"),
          SpaceHorizontalMedium(),
          InfoCell(
              title: "commission".tr,
              text: "৳ ${feesAndCharges.CommissionAmount.toStringAsFixed(2)}"),
        ],
      ),
      Row(
        children: [
          InfoCell(
              title: "charge".tr,
              text: "৳ ${feesAndCharges.ChargeAmount.toStringAsFixed(2)}"),
          SpaceHorizontalMedium(),
          InfoCell(
              title: "net_amount".tr,
              text: "৳ ${feesAndCharges.TotalPayable.toStringAsFixed(2)}"),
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
                  " ৳ ${feesAndCharges.NewBalance.toStringAsFixed(2)}",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
            ),
          ),
        ),
      ),
    ];
  }

  List<Widget> getMockTransactionInfoCells(TrnsController controller, payload) {
    return [
      payload != null
          ? Row(
              children: [
                InfoCell(
                    title: "transaction_number".tr,
                    text: "${payload['trxId']}",
                    enableCopy: true),
                SpaceHorizontalMedium(),
                InfoCell(
                    title: "date".tr,
                    text: DateTimeUtil.getCurrentDateTime(
                        date: DateTime.now(),
                        format: DateTimeUtil.DATE_TIME_FORMAT_1)),
                // text: DateFormat("hh:mm").format(DateTime.now())),
              ],
            )
          : SizedBox.shrink(),
      Row(
        children: [
          InfoCell(title: "amount".tr, text: "৳ 200"),
          SpaceHorizontalMedium(),
          InfoCell(title: "instant_commission".tr, text: "৳ 10"),
        ],
      ),
      Row(
        children: [
          InfoCell(title: "charge".tr, text: "৳ 2"),
          SpaceHorizontalMedium(),
          InfoCell(title: "net_amount".tr, text: "৳ 202"),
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
              "new_balance".tr + " ৳ 10,000",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
            ),
          ),
        ),
      ),
    ];
  }

  List<Widget> getDPDCPostPaidTransactionInfoCells(
      TrnsController controller, payload) {
    return [
      payload != null
          ? Row(
              children: [
                InfoCell(
                    title: "transaction_number_dpdc_postpaid".tr,
                    text: "${payload['trxId']}",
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
              text:
                  "৳ ${controller.feesAndCommissionModel.amount.toStringAsFixed(2)}"),
          SpaceHorizontalMedium(),
          InfoCell(
              title: "commission".tr,
              text:
                  "৳ ${controller.feesAndCommissionModel.commission.toStringAsFixed(2)}"),
        ],
      ),
      Row(
        children: [
          InfoCell(
              title: "charge".tr,
              text:
                  "৳ ${controller.feesAndCommissionModel.transactionFee.toStringAsFixed(2)}"),
          SpaceHorizontalMedium(),
          InfoCell(
              title: "total_amount_2".tr,
              text:
                  "৳ ${controller.feesAndCommissionModel.totalAmount.toStringAsFixed(2)}"),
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
              // "new_balance".tr +
              //     " ৳ ${feesAndCharges.NewBalance.toStringAsFixed(2)}",
              "new_balance".tr +
                  " ৳ ${(controller.walletBalance - controller.feesAndCommissionModel.totalAmount).toStringAsFixed(2)}",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
            ),
          ),
        ),
      ),
    ];
  }

  List<Widget> getBPDBPRTransactionInfoCells(
      TrnsController controller, payload) {
    return [
      payload != null
          ? Row(
              children: [
                InfoCell(
                    title: "transaction_number".tr,
                    text: "${payload['trxId']}",
                    enableCopy: true),
                SpaceHorizontalMedium(),
                InfoCell(
                    title: "date".tr,
                    text: DateTimeUtil.getCurrentDateTime(
                        date: DateTime.now(),
                        format: DateTimeUtil.DATE_TIME_FORMAT_1)),
                // text: DateFormat("hh:mm").format(DateTime.now())),
              ],
            )
          : SizedBox.shrink(),
      Row(
        children: [
          InfoCell(
              title: "amount".tr,
              text: "৳ ${controller.feesAndCommissionModel.amount}"),
          SpaceHorizontalMedium(),
          InfoCell(
              title: "commission".tr,
              text:
                  "৳ ${controller.feesAndCommissionModel.commission.toStringAsFixed(2)}"),
        ],
      ),
      Row(
        children: [
          InfoCell(
              title: "charge".tr,
              text: "৳ ${controller.feesAndCommissionModel.transactionFee}"),
          SpaceHorizontalMedium(),
          InfoCell(
              title: "net_amount".tr,
              text: "৳ ${controller.feesAndCommissionModel.totalAmount}"),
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
                  " ৳ ${(controller.walletBalance - controller.feesAndCommissionModel.totalAmount).toStringAsFixed(2)}",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
            ),
          ),
        ),
      ),
    ];
  }

  List<Widget> getDPDCPrepaidTransactionInfoCells(
      TrnsController controller, payload) {
    return [
      payload != null
          ? Row(
              children: [
                InfoCell(
                    title: "transaction_number".tr,
                    text: "${payload['trxId']}",
                    enableCopy: true),
                SpaceHorizontalMedium(),
                InfoCell(
                    title: "date".tr,
                    text: DateTimeUtil.getCurrentDateTime(
                        date: DateTime.now(),
                        format: DateTimeUtil.DATE_TIME_FORMAT_1)),
                // text: DateFormat("hh:mm").format(DateTime.now())),
              ],
            )
          : SizedBox.shrink(),
      Row(
        children: [
          InfoCell(
              title: "amount".tr,
              text: "৳ ${controller.feesAndCommissionModel.amount}"),
          SpaceHorizontalMedium(),
          InfoCell(
              title: "commission".tr,
              text:
                  "৳ ${controller.feesAndCommissionModel.commission.toStringAsFixed(2)}"),
        ],
      ),
      Row(
        children: [
          InfoCell(
              title: "charge".tr,
              text: "৳ ${controller.feesAndCommissionModel.transactionFee}"),
          SpaceHorizontalMedium(),
          InfoCell(
              title: "total_amount".tr,
              text: "৳ ${controller.feesAndCommissionModel.totalAmount}"),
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
                  " ৳ ${(controller.walletBalance - controller.feesAndCommissionModel.totalAmount).toStringAsFixed(2)}",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
            ),
          ),
        ),
      ),
    ];
  }

  List<Widget> getREBPostpaidTransactionInfoCells(
      TrnsController controller, payload) {
    return [
      payload != null
          ? Row(
              children: [
                InfoCell(
                    title: "transaction_number".tr,
                    text: "${payload['trxId']}",
                    enableCopy: true),
                SpaceHorizontalMedium(),
                InfoCell(
                    title: "date".tr,
                    text: DateTimeUtil.getCurrentDateTime(
                        date: DateTime.now(),
                        format: DateTimeUtil.DATE_TIME_FORMAT_1)),
                // text: DateFormat("hh:mm").format(DateTime.now())),
              ],
            )
          : SizedBox.shrink(),
      Row(
        children: [
          InfoCell(
              title: "amount".tr,
              text: "৳ ${controller.feesAndCommissionModel.amount}"),
          SpaceHorizontalMedium(),
          InfoCell(
              title: "commission".tr,
              text:
                  "৳ ${controller.feesAndCommissionModel.commission.toStringAsFixed(2)}"),
        ],
      ),
      Row(
        children: [
          InfoCell(
              title: "charge".tr,
              text: "৳ ${controller.feesAndCommissionModel.transactionFee}"),
          SpaceHorizontalMedium(),
          InfoCell(
              title: "net_amount".tr,
              text: "৳ ${controller.feesAndCommissionModel.totalAmount}"),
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
                  " ৳ ${(controller.walletBalance - controller.feesAndCommissionModel.totalAmount).toStringAsFixed(2)}",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
            ),
          ),
        ),
      ),
    ];
  }

  Widget getNidTransactionSummary(TrnsController controller) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "NID Fees:",
            style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_SMALL, color: PrimaryColor),
          ),
          Text(
            "NID Number: ${controller.nidNumberTextController.text}",
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
          ),
          Text(
            "Correction Type: ${controller.selectedCorrectionType.description}",
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
          ),
        ],
      );

  Widget getCashInTransactionSummary(TrnsController controller) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "To: " + controller.recipientPhoneNumberController.text,
            style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_SMALL, color: PrimaryColor),
          ),
        ],
      );

  Widget getInstitutionTransactionSummary(TrnsController controller) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            getTrnsAppBarTitle(
                transactionType: int.parse(Get.parameters['trnsType'])),
            style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_SMALL, color: PrimaryColor),
          ),
          Text(
            "Student ID: " + controller.recipientPhoneNumberController.text,
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
          ),
          if (controller.selectedCompany.flow == 2) ...[
            Text(
              'bill_month'.tr +
                  ' : ${controller.billMonths[controller.institutionBillMonth]}',
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
            ),
          ] else ...[
            Text(
              'short_name'.tr + ' : ${controller.recipientShortName.text}',
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
            ),
            Text(
              'number_of_months'.tr + ' : ${controller.noOfMonths.toString()}',
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
            ),
          ]
        ],
      );

  List<Widget> generateDynamicWidgets(List<Payload> payload) {
    return payload
        .where((item) => item.key != "hasCustomAmount")
        .map<Widget>((item) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.label + ": ",
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
          ),
          Text(
            item.value,
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
          ),
          SpaceVerticalMedium(),
        ],
      );
    }).toList();
  }

  /// Function to check if a key exists in the dynamic response payload
  Object keyExistsInPayload({List<Payload> payload, String key}) {
    payload.forEach((element) {
      if (element.key == key)
        return {
          "result": true,
          "key": key,
          "label": element.label,
          "value": element.value
        };
    });

    return {
      "result": true,
    };
  }

  List<Widget> institutionTextDynamicTransactionSummary(
      TrnsController controller) {
    return [
      Text(
        "To: ${controller.selectedCompany.description}",
        style: TextStyle(
            fontSize: Dimensions.FONT_SIZE_SMALL, color: PrimaryColor),
      ),
      Text(
        "Biller Number: ${controller.recipientPhoneNumberController.text}",
        style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
      ),
      // if (keyExistsInPayload(
      //     payload: controller.institutePreviewPaymentModel.payload,
      //     key: "billNumber")) ...[
      //   Text(
      //     "meter_no".tr +
      //         ": ${controller.institutePreviewPaymentModel.payload[0].key ?? ""}",
      //     style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
      //   ),
      // ]
    ];
  }

  Widget getInstitutionDynamicTransactionSummary(
      TrnsController controller, payload) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: institutionTextDynamicTransactionSummary(controller),
          ),
        ),

        /// Download Receipt Button
        payload != null && payload.containsKey('trxId')
            ? Expanded(
                flex: 1,
                child: Container(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        child: Text(
                          'download_receipt'.tr.toUpperCase(),
                          style: TextStyle(
                              fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL),
                        ),
                        onPressed: () {
                          Get.toNamed(RouteHelper.getReceiptDetailsRoute(),
                              arguments: [
                                {"transactionId": payload['trxId']},
                                {
                                  "transactionType":
                                      ReceiptService.getServiceCode(
                                          ServiceType.School_Payment)
                                }
                              ]);
                        },
                        style: ButtonStyle(
                          padding: MaterialStateProperty.all(
                              EdgeInsets.symmetric(vertical: 8, horizontal: 8)),
                          backgroundColor: MaterialStateColor.resolveWith(
                              (states) => PrimaryColor),
                          shape:
                              MaterialStateProperty.all<RoundedRectangleBorder>(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadiusSmall,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : SizedBox.shrink(),
      ],
    );
  }

  List<Widget> getDynamicInstitutionTransactionInfoCells(
      TrnsController controller, payload) {
    String billAmount = controller.institutePreviewPaymentModel.isCustomAmount
        ? controller.amountTextController.text
        : controller.institutePreviewPaymentModel.billAmount;

    String newBalance = payload != null
        ? controller.walletBalance.toStringAsFixed(2)
        : (controller.walletBalance -
                controller.institutePreviewPaymentModel.totalAmount)
            .toStringAsFixed(2);
    return [
      payload != null
          ? Row(
              children: [
                InfoCell(
                    title: "transaction_id".tr,
                    text: "${payload['trxId']}",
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
          InfoCell(title: "amount".tr, text: "৳ $billAmount"),
          SpaceHorizontalMedium(),
          InfoCell(title: "commission".tr, text: "৳ 0.00"),
        ],
      ),
      Row(
        children: [
          InfoCell(
              title: "charge".tr,
              text:
                  "৳ ${controller.institutePreviewPaymentModel.chargeAmount}"),
          SpaceHorizontalMedium(),
          InfoCell(
              title: "total_amount_2".tr,
              text:
                  "৳ ${controller.institutePreviewPaymentModel.totalAmount.toStringAsFixed(2)}"),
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
              "new_balance".tr + " ৳ $newBalance",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
            ),
          ),
        ),
      ),
    ];
  }

  Widget getInsuranceTransactionSummary(TrnsController controller) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            getTrnsAppBarTitle(
                transactionType: int.parse(Get.parameters['trnsType'])),
            style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_SMALL, color: PrimaryColor),
          ),
          Text(
            "Company Name: " + controller.selectedCompany.description,
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
          ),
          Text(
            "Policy Number: " + controller.policyNumberController.text,
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
          ),
        ],
      );

  Widget getDPDCPostPaidSummary(TrnsController controller, payload) {
    String billingDate =
        "${AppConstants.Months[int.parse(controller.billingMonthController.text.substring(4, 6)) - 1]} ${controller.billingMonthController.text.substring(0, 4)}";

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "To: ${controller.selectedCompany.description}",
                style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_SMALL, color: PrimaryColor),
              ),
              Row(children: [
                Flexible(
                  child: Text(
                    "customer_number".tr +
                        ": ${controller.customerNumberController.text ?? ""}",
                    style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                  ),
                ),
              ]),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      "customer_name".tr + ": ${controller.customerName ?? ""}",
                      style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                    ),
                  ),
                ],
              ),
              // Text(
              //   "bill_month".tr + ": ${billingDate}",
              //   style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
              // ),
            ],
          ),
        ),

        /// Button
        payload != null && payload.containsKey('trxId')
            ? Container(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      child: Text(
                        'download_receipt'.tr.toUpperCase(),
                        style: TextStyle(
                            fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL),
                      ),
                      onPressed: () {
                        controller.DPDCPostpaidReceipt(
                            that: this, trxId: payload['trxId']);
                      },
                      style: ButtonStyle(
                        padding: MaterialStateProperty.all(
                            EdgeInsets.symmetric(vertical: 8, horizontal: 8)),
                        backgroundColor: MaterialStateColor.resolveWith(
                            (states) => PrimaryColor),
                        shape:
                            MaterialStateProperty.all<RoundedRectangleBorder>(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadiusSmall,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : SizedBox.shrink(),
      ],
    );
  }

  Widget getDPDCPrePaidSummary(TrnsController controller, payload) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flexible(
          flex: 1,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "To: ${controller.selectedCompany.description}",
                style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_SMALL, color: PrimaryColor),
              ),
              Text(
                "customer_no".tr +
                    ": ${controller.customerNumberController.text ?? ""}",
                style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
              ),
            ],
          ),
        ),

        /// Button
        payload != null && payload.containsKey('trxId')
            ? Container(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      child: Text(
                        'download_receipt'.tr.toUpperCase(),
                        style: TextStyle(
                            fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL),
                      ),
                      onPressed: () {
                        controller.DPDCPrepaidReceipt(
                            that: this, trxId: payload['trxId']);
                      },
                      style: ButtonStyle(
                        padding: MaterialStateProperty.all(
                            EdgeInsets.symmetric(vertical: 8, horizontal: 8)),
                        backgroundColor: MaterialStateColor.resolveWith(
                            (states) => PrimaryColor),
                        shape:
                            MaterialStateProperty.all<RoundedRectangleBorder>(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadiusSmall,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : SizedBox.shrink(),
      ],
    );
  }

  Widget getDESCOPostPaidSummary(TrnsController controller) {
    // String billingDate =
    //     "${AppConstants.Months[int.parse(controller.billingMonthController.text.substring(4, 6)) - 1]} ${controller.billingMonthController.text.substring(0, 4)}";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "To: DESCO (Postpaid)",
          style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_SMALL, color: PrimaryColor),
        ),
        // Text(
        //   "meter_no".tr + ": ${controller.customerNumberController.text ?? ""}",
        //   style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
        // ),
        Text(
          "bill_number".tr + ": ${controller.customerNumberController.text}",
          style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
        ),
      ],
    );
  }

  Widget getDESCOPrePaidSummary(TrnsController controller) {
    // String billingDate =
    //     "${AppConstants.Months[int.parse(controller.billingMonthController.text.substring(4, 6)) - 1]} ${controller.billingMonthController.text.substring(0, 4)}";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "To: DESCO (Prepaid)",
          style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_SMALL, color: PrimaryColor),
        ),
        Text(
          "account_number".tr +
              ": ${controller.customerNumberController.text ?? ""}",
          style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
        ),
      ],
    );
  }

  Widget getNESCOPrePaidSummary(TrnsController controller, dynamic payload) {
    return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          /// Details
          Expanded(
            flex: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "to".tr + ": " + "NESCO_Prepaid".tr,
                  style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_SMALL,
                      color: PrimaryColor),
                ),
                Text(
                  "meter_no".tr +
                      ": ${controller.customerNumberController.text ?? ""}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
              ],
            ),
          ),

          /// Button
          payload != null && payload.containsKey('trxId')
              ? Container(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        child: Text(
                          'download_receipt'.tr.toUpperCase(),
                          style: TextStyle(
                              fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL),
                        ),
                        onPressed: () {
                          Get.toNamed(RouteHelper.getReceiptDetailsRoute(),
                              arguments: [
                                {"transactionId": payload['trxId']},
                                {
                                  "transactionType":
                                      ReceiptService.getServiceCode(
                                          ServiceType.NESCO_PREPAID)
                                }
                              ]);
                        },
                        style: ButtonStyle(
                          padding: MaterialStateProperty.all(
                              EdgeInsets.symmetric(vertical: 8, horizontal: 8)),
                          backgroundColor: MaterialStateColor.resolveWith(
                              (states) => PrimaryColor),
                          shape:
                              MaterialStateProperty.all<RoundedRectangleBorder>(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadiusSmall,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : SizedBox.shrink(),
        ]);
  }

  Widget getNESCOPostPaidSummary(TrnsController controller, dynamic payload) {
    return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          /// Details
          Expanded(
            flex: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "to".tr + ": " + "NESCO_Postpaid".tr,
                  style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_SMALL,
                      color: PrimaryColor),
                ),
                Text(
                  "meter_no".tr +
                      ": ${controller.customerNumberController.text ?? ""}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
              ],
            ),
          ),

          /// Button
          payload != null && payload.containsKey('trxId')
              ? Container(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        child: Text(
                          'download_receipt'.tr.toUpperCase(),
                          style: TextStyle(
                              fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL),
                        ),
                        onPressed: () {
                          Get.toNamed(RouteHelper.getReceiptDetailsRoute(),
                              arguments: [
                                {"transactionId": payload['trxId']},
                                {
                                  "transactionType":
                                      ReceiptService.getServiceCode(
                                          ServiceType.NESCO_POSTPAID)
                                }
                              ]);
                        },
                        style: ButtonStyle(
                          padding: MaterialStateProperty.all(
                              EdgeInsets.symmetric(vertical: 8, horizontal: 8)),
                          backgroundColor: MaterialStateColor.resolveWith(
                              (states) => PrimaryColor),
                          shape:
                              MaterialStateProperty.all<RoundedRectangleBorder>(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadiusSmall,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : SizedBox.shrink(),
        ]);
  }

  Widget getB2bRefundSummary(TrnsController controller) {
    // String billingDate =
    //     "${AppConstants.Months[int.parse(controller.billingMonthController.text.substring(4, 6)) - 1]} ${controller.billingMonthController.text.substring(0, 4)}";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "To: ${controller.isRefundDSR ? 'DSO' : 'Distributor'} (${controller.recipientPhoneNumberController.text})",
          style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_SMALL, color: PrimaryColor),
        ),
      ],
    );
  }

  /// Get Polli Bidyut PrePaid Transaction Summary
  Widget getREBPrepaidSummary(TrnsController controller, payload) {
    // if (payload != null && payload.containsKey('trxId'))
    //   print("Summary payload: ${payload['trxId']}");
    return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          /// Details
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "to".tr + ": " + "REBPrepaid".tr,
                style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                    color: PrimaryColor),
              ),
              Text(
                "meter_no".tr + ": ${controller.customerNumberController.text}",
                style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
              ),
            ],
          ),

          /// Button
          payload != null && payload.containsKey('trxId')
              ? Container(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        child: Text(
                          'download_receipt'.tr.toUpperCase(),
                          style: TextStyle(
                              fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL),
                        ),
                        onPressed: () {
                          controller.REBPrepaidReceipt(
                              that: this, trxId: payload['trxId']);
                          // controller.REBPrepaidReceipt(
                          //     that: this, trxId: 'REBPRPC32SJJDQI88690252');
                          // generatePdf();
                        },
                        style: ButtonStyle(
                          padding: MaterialStateProperty.all(
                              EdgeInsets.symmetric(vertical: 8, horizontal: 8)),
                          backgroundColor: MaterialStateColor.resolveWith(
                              (states) => PrimaryColor),
                          shape:
                              MaterialStateProperty.all<RoundedRectangleBorder>(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadiusSmall,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : SizedBox.shrink(),
        ]);
  }

  /// Get Polli Bidyut Post Paid Transaction Summary
  Widget getREBPPostPaidSummary(TrnsController controller, payload) {
    // if (payload != null && payload.containsKey('trxId'))
    //   print("Summary payload: ${payload['trxId']}");
    return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          /// Details
          Flexible(
            flex: 1,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "to".tr + ": " + "REBPostpaid".tr,
                  style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      color: PrimaryColor),
                ),
                Text(
                  "sms_account_number".tr +
                      ": ${controller.customerNumberController.text}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
                ),
              ],
            ),
          ),

          /// Button
          payload != null && payload.containsKey('trxId')
              ? Container(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        child: Text(
                          'download_receipt'.tr.toUpperCase(),
                          style: TextStyle(
                              fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL),
                        ),
                        onPressed: () {
                          controller.REBPostpaidReceipt(
                              that: this, trxId: payload['trxId']);
                        },
                        style: ButtonStyle(
                          padding: MaterialStateProperty.all(
                              EdgeInsets.symmetric(vertical: 8, horizontal: 8)),
                          backgroundColor: MaterialStateColor.resolveWith(
                              (states) => PrimaryColor),
                          shape:
                              MaterialStateProperty.all<RoundedRectangleBorder>(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadiusSmall,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : SizedBox.shrink(),
        ]);
  }

  /// Get Ek Pay Transaction Summary
  Widget getEkPaySummary(TrnsController controller, payload) {
    // if (payload != null && payload.containsKey('trxId'))
    //   print("Summary payload: ${payload['trxId']}");
    return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          /// Details
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "to".tr +
                    ": " +

                    /// Get the Trns Type parameter from route and match with the the TrnsType enum
                    /// Ex: if the route contains 'WASADE' then the TrnsType will be 'Trnstype.WASADE'
                    /// Then we split the string and get the last word which is 'WASADE'
                    '${TrnsType.values[int.parse(Get.parameters["trnsType"])].toString().split('.').last}'
                        .tr,
                style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                    color: PrimaryColor),
              ),
              if (int.parse(Get.parameters['trnsType']) ==
                  TrnsType.BAKHRE.index) ...[
                Text(
                  '${"customer_online_code".tr + ": " + controller.customerNumberController.text}',
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
                )
              ] else if ((int.parse(Get.parameters['trnsType']) ==
                      TrnsType.WZPDCE.index) ||
                  (int.parse(Get.parameters['trnsType']) ==
                      TrnsType.JALGE.index) ||
                  (int.parse(Get.parameters['trnsType']) ==
                      TrnsType.KGDCL.index) ||
                  (int.parse(Get.parameters['trnsType']) ==
                      TrnsType.PASGE.index)) ...[
                Text(
                  '${"account_number".tr + ": " + controller.customerNumberController.text}',
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
                )
              ] else ...[
                Text(
                  '${"bill_number".tr + ": " + controller.customerNumberController.text}',
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
                ),
              ],
            ],
          ),

          /// Button
          payload != null && payload.containsKey('trxId')
              ? Container(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        child: Text(
                          'download_receipt'.tr.toUpperCase(),
                          style: TextStyle(
                              fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL),
                        ),
                        onPressed: () {
                          Get.toNamed(RouteHelper.getReceiptDetailsRoute(),
                              arguments: [
                                {"transactionId": payload['trxId']},
                                {
                                  "transactionType":
                                      controller.selectedEkPayBillerType
                                }
                              ]);
                        },
                        style: ButtonStyle(
                          padding: MaterialStateProperty.all(
                              EdgeInsets.symmetric(vertical: 8, horizontal: 8)),
                          backgroundColor: MaterialStateColor.resolveWith(
                              (states) => PrimaryColor),
                          shape:
                              MaterialStateProperty.all<RoundedRectangleBorder>(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadiusSmall,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : SizedBox.shrink(),
        ]);
  }

  Widget getMerchantPaymentTransactionSummary(TrnsController controller) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "To: " + controller.merchantNameController.text,
            style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_DEFAULT, color: PrimaryColor),
          ),
        ],
      );

  Widget getBPDBSummary(TrnsController controller, payload) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "To: ${controller.selectedCompany.description}",
              style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_SMALL, color: PrimaryColor),
            ),
            Text(
              "meter_no".tr +
                  ": ${controller.customerNumberController.text ?? ""}",
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
            ),
          ],
        ),

        /// Button
        payload != null && payload.containsKey('trxId')
            ? Container(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      child: Text(
                        'download_receipt'.tr.toUpperCase(),
                        style: TextStyle(
                            fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL),
                      ),
                      onPressed: () {
                        controller.BPDBPRReceipt(
                            that: this, trxId: payload['trxId']);
                      },
                      style: ButtonStyle(
                        padding: MaterialStateProperty.all(
                            EdgeInsets.symmetric(vertical: 8, horizontal: 8)),
                        backgroundColor: MaterialStateColor.resolveWith(
                            (states) => PrimaryColor),
                        shape:
                            MaterialStateProperty.all<RoundedRectangleBorder>(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadiusSmall,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : SizedBox.shrink(),
      ],
    );
  }

  void resetThisPage(TrnsController controller) {
    controller.isLoading = false;
    controller.ErrorMessage = '';
    controller.pinValid = false;
    pinCodeController.clear();
  }

  void getProcessingDialog({String message = "processing"}) {
    Get.dialog(
        WillPopScope(
          onWillPop: () {},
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

  void getSuccessDialog(TrnsController controller, payload) {
    String descText = '';
    successMessage = '';
    if (payload.containsKey('message')) successMessage = payload['message'];

    if (Get.parameters['trnsType'] == TrnsType.CashIn.index.toString())
      descText = '${'transferred_successfully'.tr}';
    else if (Get.parameters['trnsType'] == TrnsType.Insurance.index.toString())
      descText = "${'insurance'.tr} ${'payment_collected_successfully'.tr}";
    else if (Get.parameters['trnsType'] == TrnsType.NIDFees.index.toString())
      descText = "nid_bill_collected_successfully".tr;
    else if (Get.parameters['trnsType'] == TrnsType.B2BREFUND.index.toString())
      descText = '${'refunded_successfully'.tr}';
    else if (Get.parameters['trnsType'] ==
        TrnsType.Institution.index.toString())
      descText = 'tuition_paid_successfully'.tr;
    else if ((Get.parameters['trnsType'] ==
            TrnsType.DPDCPostPaid.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.DPDCPrePaid.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.DESCOPrePaid.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.DESCOPostPaid.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.NESCOPrepaid.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.NESCOPostpaid.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.REBPrepaid.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.WASADE.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.WASAKE.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.BAKHRE.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.WZPDCE.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.JALGE.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.KGDCL.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.PASGE.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.LNTXE.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.BPDBPR.index.toString()))
      descText = '${'bill_paid_successfully'.tr}';
    else if (Get.parameters['trnsType'] ==
        TrnsType.MerchantPayment.index.toString())
      descText = '${'payment_collected_successfully'.tr}';

    showMessageDialog(
        onClose: () => controller.backToHome(),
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
                      text: "৳ ${controller.amountTextController.text}",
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
                child: getTransactionSummary(controller, payload),
              ),
            ),
            SpaceVerticalMedium(),
            ...getTransactionAmountInfoCells(
                controller: controller, payload: payload),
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
        footerWidgetOnTap: () => controller.backToHome());
  }

  void getMockSuccessDialog(TrnsController controller, payload) {
    String descText = '';
    successMessage = '';
    if (payload.containsKey('message')) successMessage = payload['message'];

    if (Get.parameters['trnsType'] == TrnsType.CashIn.index.toString())
      descText = '${'transferred_successfully'.tr}';
    else if (Get.parameters['trnsType'] == TrnsType.Insurance.index.toString())
      descText = "${'insurance'.tr} ${'payment_collected_successfully'.tr}";
    else if (Get.parameters['trnsType'] == TrnsType.NIDFees.index.toString())
      descText = "nid_bill_collected_successfully".tr;
    else if (Get.parameters['trnsType'] == TrnsType.B2BREFUND.index.toString())
      descText = '${'refunded_successfully'.tr}';
    else if (Get.parameters['trnsType'] ==
        TrnsType.Institution.index.toString())
      descText = 'tuition_paid_successfully'.tr;
    else if ((Get.parameters['trnsType'] ==
            TrnsType.DPDCPostPaid.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.DPDCPrePaid.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.DESCOPrePaid.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.DESCOPostPaid.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.NESCOPrepaid.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.NESCOPostpaid.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.REBPrepaid.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.WASADE.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.WASAKE.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.BAKHRE.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.WZPDCE.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.JALGE.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.KGDCL.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.PASGE.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.LNTXE.index.toString() ||
        Get.parameters['trnsType'] == TrnsType.BPDBPR.index.toString()))
      descText = '${'bill_paid_successfully'.tr}';
    else if (Get.parameters['trnsType'] ==
        TrnsType.MerchantPayment.index.toString())
      descText = '${'payment_collected_successfully'.tr}';

    showMessageDialog(
        onClose: () => controller.backToHome(),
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
                      text: "৳ 200", style: TextStyle(color: PrimaryColor)),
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
                child: getTransactionSummary(controller, payload),
              ),
            ),
            SpaceVerticalMedium(),
            ...getTransactionAmountInfoCells(
                controller: controller, payload: payload),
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
        footerWidgetOnTap: () => controller.backToHome());
  }

  void getErrorDialog(TrnsController controller, String errorText) {
    Get.dialog(
        WillPopScope(
          onWillPop: () {
            Get.back();
            // resetThisPage(controller);
            controller.update();
          },
          child: AppDialog(
            // onClose: () {
            //   Get.back();
            //   resetThisPage(controller);
            //   controller.update();
            // },
            isDismissible: false,
            padding: EdgeInsets.only(top: 10),
            child: Container(
              child: Container(
                constraints: BoxConstraints(
                  minHeight: 100,
                  minWidth: double.infinity,
                ),
                child: Container(
                    // color: Colors.red,
                    child: Column(
                  children: [
                    Container(
                        // color: Colors.pink,
                        child: SvgPicture.asset(
                      ImageConstants.TRNS_ALERT,
                      height: 125,
                      fit: BoxFit.fitHeight,
                    )),
                    SpaceVerticalMedium(),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        errorText,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SpaceVerticalMedium(),
                    GestureDetector(
                      onTap: () {
                        Get.back();
                        resetThisPage(controller);
                        // controller.update();
                      },
                      child: CardWrap(
                        cardWidth: double.maxFinite,
                        cardHeight: 51,
                        color: ErrorColor,
                        child: Container(
                          child: Center(
                              child: Text(
                            "please_try_again".tr,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: Dimensions.FONT_SIZE_LARGE,
                                color: BtnTextColor),
                          )),
                        ),
                      ),
                    )
                  ],
                )),
              ),
            ),
          ),
        ),
        barrierDismissible: false);
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
        child: GetBuilder<TrnsController>(initState: (_) {
      TrnsController controller = Get.find<TrnsController>();
      resetThisPage(controller);
      controller.isLoading = true;
      controller.checkBalanceAndFetchCharges(setLoading: true, screen: this);
    }, builder: (controller) {
      return Scaffold(
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.only(
              left: AppLeftPadding,
              right: AppRightPadding,
              bottom: FooterButtonPadding),
          child: LayoutBuilder(
            builder: (BuildContext lcontext, BoxConstraints lconstraints) =>
                Container(
              width: lconstraints.maxWidth,
              decoration: BoxDecoration(
                // shape: BoxShape.circle,
                borderRadius: BorderRadius.all(Radius.circular(100)),
              ),
              child: ConfirmationSlider(
                disabled: !controller.pinValid,
                text: 'slide_to_pay'.tr,
                backgroundColorEnd: Colors.green,
                onConfirmation: () {
                  controller.transactionSubmit(
                      this, int.parse(Get.parameters['trnsType']));
                },
              ),
            ),
          ),
        ),
        appBar: CustomAppBar(
            title: getTrnsAppBarTitle(
                transactionType: int.parse(Get.parameters['trnsType']),
                overWriteTitle: controller.companyAppBarTitle())),
        body: controller.isLoading
            ? Container(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            : SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.only(
                      left: AppLeftPadding, right: AppRightPadding, top: 30),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Text(
                          "transaction_summary".tr,
                          style: TextStyle(
                              fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE),
                        ),
                      ),
                      SpaceVerticalMedium(),
                      CardWrap(
                        boxConstraints: new BoxConstraints(
                          minHeight: 63.0,
                        ),
                        cardWidth: double.maxFinite,
                        color: COLOR_INPUT_TEXT_BACKGROUND,
                        child: Padding(
                          padding: const EdgeInsets.all(15.0),
                          child: getTransactionSummary(controller),
                        ),
                      ),
                      SpaceVerticalMedium(),
                      ...getTransactionAmountInfoCells(controller: controller),
                      SpaceVerticalMedium(),
                      Center(
                        child: Text(
                          "enter_your_pin_correctly".tr,
                        ),
                      ),
                      SpaceVerticalMedium(),
                      PinCodeTextField(
                        controller: pinCodeController,
                        obscureText: true,
                        appContext: context,
                        length: 4,
                        // obscureText: signinController.obscurePin.value,
                        animationType: AnimationType.fade,
                        pinTheme: PinTheme(
                          shape: PinCodeFieldShape.box,
                          borderRadius: BorderRadius.circular(5),
                          fieldHeight: SizeConfig.screenHeight * 0.07,
                          fieldWidth: (SizeConfig.screenWidth - (40 + 120)) / 4,
                          activeColor: Colors.grey.withOpacity(.5),
                          selectedColor: PrimaryColor,
                          inactiveColor: Colors.grey.withOpacity(.5),
                          inactiveFillColor: Colors.white,
                          activeFillColor: Colors.white,
                          selectedFillColor: Colors.white,
                        ),
                        animationDuration: Duration(milliseconds: 300),
                        backgroundColor: Colors.white,
                        enableActiveFill: true,

                        keyboardType: TextInputType.number,
                        boxShadows: [ShadowMedium],
                        //errorAnimationController: errorController,
                        // controller: ctrl1,
                        onCompleted: (v) {
                          print("Completed");
                          controller.pinValid = true;
                          controller.update();
                        },
                        onChanged: (value) {
                          // if (value.length == 4) {
                          //   controller.pinValid = true;
                          // }
                          print(value);
                          controller.pinValid = false;
                        },
                        beforeTextPaste: (text) {
                          print("Allowing to paste $text");
                          //if you return true then it will show the paste confirmation dialog. Otherwise if false, then nothing will happen.
                          //but you can show anything you want here, like your pop up saying wrong paste format or etc
                          return false;
                        },
                      ),
                    ],
                  ),
                ),
              ),
      );
    }));
  }
}

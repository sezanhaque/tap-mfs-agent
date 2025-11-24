import 'package:agentapp/services/receipt_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../controller/army_recrt_fees_controller.dart';
import '../helper/colors_utils.dart';
import '../helper/route_helper.dart';
import '../helper/ui_utils.dart';
import '../models/army_recruitment_fees/payment/response/army_recrt_pay_bill_response_model.dart';
import '../util/date_time_util.dart';
import '../util/dimensions.dart';
import '../util/image_constants.dart';
import '../view/commonComponents/card.dart';
import '../view/commonComponents/custom_download_button.dart';
import '../view/commonComponents/info_cell.dart';

class ArmyRecrtWidgetService {
  static final ArmyRecrtWidgetService _instance =
      ArmyRecrtWidgetService._internal();

  ArmyRecrtWidgetService._internal();

  factory ArmyRecrtWidgetService() => _instance;

  Widget getTransactionSummary({
    required ArmyRecrtFeesController controller,
    ArmyRecrtPayBillResponseModel? payload,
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
                  "${"to".tr}: ${controller.selectedArmyRecrtFees.circularName!}",
                  style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                    color: PrimaryColor,
                  ),
                ),
                Text(
                  "${"application_code".tr}: ${controller.billDetails?.applicationCode!}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
                ),
                // SpaceVerticalMedium(),
              ],
            ),
          ),
        ),

        /// Download Receipt Button
        payload != null
            ? CustomDownloadButton(
                text: 'download_receipt'.tr.toUpperCase(),
                onPressed: () {
                  Get.toNamed(
                    RouteHelper.getReceiptDetailsRoute(),
                    arguments: [
                      {"transactionId": payload.trxRefNo},
                      {
                        "transactionType": ReceiptService.getServiceCode(
                          ServiceType.MODC,
                        ),
                      },
                    ],
                    preventDuplicates: false,
                  );
                },
              )
            : SizedBox.shrink(),
      ],
    );
  }

  List<Widget> getTransactionInfoCells({
    required ArmyRecrtFeesController controller,
    ArmyRecrtPayBillResponseModel? payload,
  }) {
    return [
      payload != null
          ? Row(
              children: [
                InfoCell(
                  title: "transaction_number".tr,
                  text: "${payload.trxRefNo}",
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
            text: "৳ ${controller.feesAndCharges!.Amount!.toStringAsFixed(2)}",
          ),
          SpaceHorizontalMedium(),
          InfoCell(
            title: "commission".tr,
            text:
                "৳ ${controller.feesAndCharges!.CommissionAmount!.toStringAsFixed(2)}",
          ),
        ],
      ),
      Row(
        children: [
          InfoCell(
            title: "charge".tr,
            text:
                "৳ ${controller.feesAndCharges!.ChargeAmount!.toStringAsFixed(2)}",
          ),
          SpaceHorizontalMedium(),
          InfoCell(
            title: "net_amount".tr,
            text:
                "৳ ${controller.feesAndCharges!.TotalPayable!.toStringAsFixed(2)}",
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
              "${"new_balance".tr} ৳ ${controller.feesAndCharges!.NewBalance!.toStringAsFixed(2)}",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
            ),
          ),
        ),
      ),
    ];
  }

  Widget successDialogBodyContent({
    required ArmyRecrtFeesController controller,
    required ArmyRecrtPayBillResponseModel payload,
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
                text: "৳ ${controller.billDetails!.amountToPay}",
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
}

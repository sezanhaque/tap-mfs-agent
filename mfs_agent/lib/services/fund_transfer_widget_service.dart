import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../controller/fund_transfer_controller.dart';
import '../helper/colors_utils.dart';
import '../helper/ui_utils.dart';
import '../models/fund_transfer/fund_transfer_response_model.dart';
import '../models/transaction/transaction_info_model.dart';
import '../util/dimensions.dart';
import '../util/image_constants.dart';
import '../util/money_format.dart';
import '../view/commonComponents/card.dart';
import '../view/commonComponents/transaction/transaction_info_widget.dart';

/// View construction for the fund transfer flow.
///
/// These widgets used to live on [FundTransferController], which forced the
/// controller to import `material`, `flutter_svg` and several view components.
/// Keeping them here mirrors `ArmyRecrtWidgetService` and leaves the controller
/// as state + orchestration only.
class FundTransferWidgetService {
  const FundTransferWidgetService();

  /// `To: [bank]` + account holder — the block shown inside the summary card.
  Widget transactionSummary(FundTransferController controller) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${"to".tr}: ${controller.selectedBank?.bankName ?? ''}",
                  style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                    color: PrimaryColor,
                  ),
                ),
                Text(
                  "${"account_holder_name".tr}: ${controller.accountHolderNameController.text}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Amount / commission / charge / net amount grid plus the projected
  /// balance. Shared by the submit screen and the success dialog; [payload]
  /// is only present once the transfer has completed.
  Widget transactionInfo(
    FundTransferController controller, {
    FundTransferResponseModel? payload,
  }) {
    return TransactionInfoWidget(
      transactionId: payload?.transactionId,
      newBalance: controller.projectedBalance,
      rows: [
        TransactionRow(
          cells: [
            InfoCellModel(
              title: "amount".tr,
              text: formatMoney(controller.amount.value),
            ),
            InfoCellModel(title: "commission".tr, text: formatMoney(0)),
          ],
        ),
        TransactionRow(
          cells: [
            InfoCellModel(
              title: "charge".tr,
              text: formatMoney(controller.transactionFee.value),
            ),
            InfoCellModel(
              title: "net_amount".tr,
              text: formatMoney(controller.totalAmount.value),
            ),
          ],
        ),
      ],
    );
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
            style: const TextStyle(color: Colors.black),
            children: <TextSpan>[
              TextSpan(
                text: formatMoney(controller.totalAmount.value),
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
            child: transactionSummary(controller),
          ),
        ),
        SpaceVerticalMedium(),
        transactionInfo(controller, payload: payload),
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

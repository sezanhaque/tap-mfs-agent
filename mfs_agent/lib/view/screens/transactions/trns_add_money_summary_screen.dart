import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controller/add_money_controller.dart';
import '../../../helper/colors_utils.dart';
import '../../../helper/route_helper.dart';
import '../../../helper/ui_utils.dart';
import '../../../models/transaction/transaction_info_model.dart';
import '../../../models/transaction/transaction_summary_info_model.dart';
import '../../../services/receipt_service.dart';
import '../../../util/dimensions.dart';
import '../../../util/image_constants.dart';
import '../../commonComponents/card.dart';
import '../../commonComponents/custom_app_bar.dart';
import '../../commonComponents/custom_download_button.dart';
import '../../commonComponents/footer_button.dart';
import '../../commonComponents/transaction/transaction_info_widget.dart';

class TrnsAddMoneySummaryScreen extends StatefulWidget {
  const TrnsAddMoneySummaryScreen({super.key});

  @override
  State<TrnsAddMoneySummaryScreen> createState() =>
      _TrnsAddMoneySummaryScreen();
}

class _TrnsAddMoneySummaryScreen extends State<TrnsAddMoneySummaryScreen> {
  final controller = Get.find<AddMoneyController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.grey[50],
      appBar: CustomAppBar(title: 'add_money'.tr),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(
          left: AppLeftPadding,
          right: AppRightPadding,
          bottom: AppRightPadding,
        ),
        child: Obx(() {
          if (controller.isButtonLoading.value) {
            return Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(PrimaryColor),
              ),
            );
          }

          return FooterButton(
            title: 'next'.tr,
            fontSize: Dimensions.FONT_SIZE_DEFAULT,
            onPress: () => controller.initAddMoney(),
          );
        }),
      ),
      body: Padding(
        padding: EdgeInsets.only(
          left: AppLeftPadding,
          right: AppRightPadding,
          top: AppRightPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBankInfoSection(),
            SpaceVerticalMedium(),
            Text(
              "billing_information".tr,
              style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                fontWeight: FontWeight.w400,
              ),
            ),
            SpaceVerticalVerySmall(),
            horizontalLine(),
            SpaceVerticalMedium(),
            CardWrap(
              boxConstraints: BoxConstraints(minHeight: 63.0),
              cardWidth: double.maxFinite,
              color: COLOR_INPUT_TEXT_BACKGROUND,
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: getTransactionSummary(
                  info: TransactionSummaryInfoModel(
                    toAccountHolderText: "account_holder_name",
                    toAccountHolderValue: controller.accountHolderName,
                    accountNumberValue: controller.accountNumber,
                  ),
                ),
              ),
            ),
            SpaceVerticalMedium(),
            Obx(
              () => Row(
                children: [
                  Checkbox(
                    value: controller.isSave.value,
                    onChanged: (val) =>
                        controller.isSave.value = val ?? false,
                    activeColor: PrimaryColor,
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  GestureDetector(
                    onTap: () =>
                        controller.isSave.value = !controller.isSave.value,
                    child: Text(
                      'save_account'.tr,
                      style: TextStyle(
                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SpaceVerticalMedium(),
            TransactionInfoWidget(
              newBalance: controller.currentBalance.value,
              rows: [
                TransactionRow(
                  cells: [
                    InfoCellModel(
                      title: "amount".tr,
                      text: "৳ ${controller.amount.toStringAsFixed(2)}",
                    ),
                    InfoCellModel(title: "commission".tr, text: "0.00"),
                  ],
                ),
                TransactionRow(
                  cells: [
                    InfoCellModel(
                      title: "charge".tr,
                      text: "৳ ${controller.transactionFee.toStringAsFixed(2)}",
                    ),
                    InfoCellModel(
                      title: "net_amount".tr,
                      text: "৳ ${controller.totalAmount.toStringAsFixed(2)}",
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget getTransactionSummary({required TransactionSummaryInfoModel info}) {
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
              children: summaryInfo(info),
            ),
          ),
        ),

        /// Download Receipt Button
        info.transactionId != null && info.transactionId!.isNotEmpty
            ? CustomDownloadButton(
                text: 'download_receipt'.tr.toUpperCase(),
                onPressed: () {
                  Get.toNamed(
                    RouteHelper.getReceiptDetailsRoute(),
                    arguments: [
                      {"transactionId": info.transactionId},
                      {
                        "transactionType": ReceiptService.getServiceCode(
                          ServiceType.School_Payment,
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

  Widget _buildBankInfoSection() {
    return Container(
      padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadiusMedium,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(borderRadius: BorderRadiusMedium),
            child: ClipRRect(
              borderRadius: BorderRadiusMedium,
              child: Image.asset(
                ImageConstants.TBL_LOGO,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.account_balance,
                    size: 32,
                    color: PrimaryColor,
                  );
                },
              ),
            ),
          ),
          SizedBox(width: Dimensions.PADDING_SIZE_DEFAULT),
          Expanded(
            child: Text(
              'trust_bank'.tr,
              style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_LARGE,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> summaryInfo(TransactionSummaryInfoModel info) {
    return [
      Text(
        "${info.toAccountHolderText?.tr}: ${info.toAccountHolderValue}",
        style: TextStyle(
          fontSize: Dimensions.FONT_SIZE_SMALL,
          color: PrimaryColor,
        ),
      ),
      Text(
        "${info.accountNumberText?.tr}: ${info.accountNumberValue}",
        style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
      ),
    ];
  }
}

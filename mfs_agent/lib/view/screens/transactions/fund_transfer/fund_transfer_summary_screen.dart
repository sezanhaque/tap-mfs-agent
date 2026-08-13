import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../controller/fund_transfer_controller.dart';
import '../../../../helper/colors_utils.dart';
import '../../../../helper/route_helper.dart';
import '../../../../helper/size_config.dart';
import '../../../../helper/ui_utils.dart';
import '../../../../models/transaction/transaction_summary_info_model.dart';
import '../../../../util/dimensions.dart';
import '../../../commonComponents/bank_header_card.dart';
import '../../../commonComponents/bottom_widget.dart';
import '../../../commonComponents/card.dart';
import '../../../commonComponents/custom_app_bar.dart';
import '../../../commonComponents/footer_button.dart';

class FundTransferSummaryScreen extends StatefulWidget {
  const FundTransferSummaryScreen({super.key});

  @override
  State<FundTransferSummaryScreen> createState() =>
      _FundTransferSummaryScreen();
}

class _FundTransferSummaryScreen extends State<FundTransferSummaryScreen> {
  final FundTransferController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CustomAppBar(title: 'fund_transfer'.tr),
      bottomNavigationBar: BottomWidget(
        children: [
          Padding(
            padding: EdgeInsets.only(
              bottom: SizeConfig.screenHeight! * FooterTextPadding,
            ),
            child: FooterButton(
              title: 'next'.tr,
              fontSize: Dimensions.FONT_SIZE_DEFAULT,
              onPress: () =>
                  Get.toNamed(RouteHelper.getFundTransferSubmitScreenRoute()),
            ),
          ),
        ],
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
            BankHeaderCard(
              logoUrl: controller.selectedBank?.logo ?? "",
              bankName: controller.selectedBank?.bankName ?? "",
            ),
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
                    toAccountHolderValue:
                        controller.accountHolderNameController.text,
                    accountNumberValue: controller.accountNumberController.text,
                  ),
                ),
              ),
            ),
            SpaceVerticalMedium(),
            Obx(() => controller.widgetService.transactionInfo(controller)),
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
      ],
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

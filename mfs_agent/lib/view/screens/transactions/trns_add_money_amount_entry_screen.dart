import 'package:agentapp/controller/add_money_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../helper/ui_utils.dart';
import '../../commonComponents/amount_input_field.dart';
import '../../commonComponents/custom_image_view.dart';
import '../../commonComponents/footer_button.dart';

class TrnsAddMoneyAmountEntryScreen extends StatefulWidget {
  const TrnsAddMoneyAmountEntryScreen({super.key});

  @override
  State<TrnsAddMoneyAmountEntryScreen> createState() =>
      _TrnsAddMoneyAmountEntryScreenState();
}

class _TrnsAddMoneyAmountEntryScreenState
    extends State<TrnsAddMoneyAmountEntryScreen> {
  final controller = Get.find<AddMoneyController>();

  final FocusNode amountInputFocusNode = FocusNode();
  final List<int> quickAmounts = [500, 1000, 2000, 5000];

  @override
  void initState() {
    super.initState();

    controller.getCurrentBalance();

    if (Get.arguments != null) {
      controller.setAccountDetails(
        accNumber: Get.arguments['accountNumber'] ?? '',
        accHolderName: Get.arguments['accountHolderName'] ?? '',
        accRemarks: Get.arguments['remarks'] ?? '',
      );
    }
    controller.amountTextController.addListener(controller.validateAmount);
  }

  @override
  void dispose() {
    controller.amountTextController.removeListener(controller.validateAmount);
    controller.amountTextController.text = "";
    controller.isValidAmount.value = false;
    amountInputFocusNode.unfocus();
    super.dispose();
  }

  Widget _buildHeaderInfoSection({
    String toPlaceHolder = 'to',
    String recipientNumber = '',
    String? url,
    String? asset,
    IconData? icon,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '${toPlaceHolder.tr} ',
                  style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                    color: SubTextColor,
                  ),
                ),
                TextSpan(
                  text: recipientNumber,
                  style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                    color: SubTextColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            softWrap: true,
            overflow: TextOverflow.visible,
          ),
        ),
        SpaceHorizontalSmall(),
        Align(
          alignment: Alignment.centerRight,
          child: CustomImageView(url: url, asset: asset, icon: icon, size: 36),
        ),
      ],
    );
  }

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
            onPress: controller.isValidAmount.value
                ? controller.onAmountNextButtonPressed
                : null,
          );
        }),
      ),
      body: Padding(
        padding: EdgeInsets.only(
          left: AppLeftPadding,
          right: AppRightPadding,
          top: AppRightPadding,
        ),
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Bank info and account number card
                      _buildHeaderInfoSection(
                        toPlaceHolder: "account_number_short",
                        recipientNumber: controller.accountNumber,
                        asset: 'assets/image/tbl_logo.png',
                      ),
                      SpaceVerticalMedium(),
                      // Amount input section
                      AmountInputField(
                        controller: controller.amountTextController,
                        focusNode: amountInputFocusNode,
                        currentBalance: controller.currentBalance,
                        quickAmounts: quickAmounts,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../controller/fund_transfer_controller.dart';
import '../../../../helper/colors_utils.dart';
import '../../../../helper/ui_utils.dart';
import '../../../../util/dimensions.dart';
import '../../../../util/image_constants.dart';
import '../../../commonComponents/amount_input_field.dart';
import '../../../commonComponents/custom_app_bar.dart';
import '../../../commonComponents/custom_image_view.dart';
import '../../../commonComponents/footer_button.dart';

class FundTransferAmountInputScreen extends StatefulWidget {
  const FundTransferAmountInputScreen({super.key});

  @override
  State<FundTransferAmountInputScreen> createState() =>
      _FundTransferAmountInputScreen();
}

class _FundTransferAmountInputScreen
    extends State<FundTransferAmountInputScreen> {
  final FundTransferController controller = Get.find<FundTransferController>();

  final TextEditingController amountTextController = TextEditingController();
  final FocusNode amountInputFocusNode = FocusNode();
  final List<int> quickAmounts = [500, 1000, 2000, 5000];

  @override
  void initState() {
    super.initState();

    controller.getCurrentBalance();
    amountTextController.addListener(validateAmount);
  }

  @override
  void dispose() {
    controller.isValidAmount.value = false;

    amountTextController.text = "";
    amountTextController.removeListener(validateAmount);
    amountTextController.dispose();
    amountInputFocusNode.unfocus();
    amountInputFocusNode.dispose();
    super.dispose();
  }

  void validateAmount() {
    final value = double.tryParse(amountTextController.text);
    controller.isValidAmount.value = value != null;
    debugPrint("isValidAmount: ${controller.isValidAmount.value}");
  }

  Widget _buildHeaderInfoSection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "account_number_short".tr,
                      style: TextStyle(
                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                        color: SubTextColor,
                      ),
                    ),
                    TextSpan(
                      text: controller.accountNumberController.text,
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
              SpaceVerticalSmall(),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "${"account_name".tr}: ",
                      style: TextStyle(
                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                        color: SubTextColor,
                      ),
                    ),
                    TextSpan(
                      text: controller.accountHolderNameController.text,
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
            ],
          ),
        ),
        Spacer(),
        Align(
          alignment: Alignment.centerRight,
          child: CachedNetworkImage(
            width: Dimensions.LOGO_WIDTH,
            height: Dimensions.LOGO_HEIGHT,
            imageUrl: controller.selectedBank?.logo ?? "",
            fit: BoxFit.contain,
            placeholder: (context, url) => CircularProgressIndicator(),
            errorWidget: (context, url, error) =>
                Image.asset(ImageConstants.TAP_LOGO, fit: BoxFit.contain),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.grey[50],
      appBar: CustomAppBar(title: 'fund_transfer'.tr),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(
          left: AppLeftPadding,
          right: AppRightPadding,
          bottom: AppRightPadding,
        ),
        child: Obx(() {
          if (controller.isLoading.value) {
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
                ? () => controller.onAmountNextButtonPressed(amountTextController.text)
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
                      _buildHeaderInfoSection(),
                      SpaceVerticalMedium(),
                      // Amount input section
                      AmountInputField(
                        controller: amountTextController,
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

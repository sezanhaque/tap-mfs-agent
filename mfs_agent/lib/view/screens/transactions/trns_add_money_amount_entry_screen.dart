import 'package:agentapp/controller/add_money_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class TrnsAddMoneyAmountEntryScreen extends StatefulWidget {
  const TrnsAddMoneyAmountEntryScreen({super.key});

  @override
  State<TrnsAddMoneyAmountEntryScreen> createState() =>
      _TrnsAddMoneyAmountEntryScreenState();
}

class _TrnsAddMoneyAmountEntryScreenState
    extends State<TrnsAddMoneyAmountEntryScreen> {
  @override
  void initState() {
    super.initState();

    final controller = Get.find<AddMoneyController>();

    if (Get.arguments != null) {
      controller.setAccountDetails(
        accNumber: Get.arguments['accountNumber'] ?? '',
        accHolderName: Get.arguments['accountHolderName'] ?? '',
        accRemarks: Get.arguments['remarks'] ?? '',
      );
    }

    controller.amountTextController.addListener(_validateAmount);
  }

  void _validateAmount() {
    if (!mounted) return;
    Get.find<AddMoneyController>().update();
  }

  @override
  void dispose() {
    Get.find<AddMoneyController>().amountTextController.removeListener(
      _validateAmount,
    );
    super.dispose();
  }

  void _onContinuePressed() async {
    final controller = Get.find<AddMoneyController>();

    final amount = double.tryParse(controller.amountTextController.text);

    if (amount == null) {
      Get.snackbar(
        'Error',
        'Please enter a valid amount',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
      return;
    }

    if (amount < controller.minAmount) {
      Get.snackbar(
        'Error',
        'Minimum amount is ${controller.minAmount.toStringAsFixed(2)} BDT',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
      return;
    }

    if (amount > controller.maxAmount) {
      Get.snackbar(
        'Error',
        'Maximum amount is ${controller.maxAmount.toStringAsFixed(2)} BDT',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
      return;
    }

    try {
      final response = await controller.getAddMoneyCharge();

      if (response.statusCode == 200) {
        Get.toNamed(RouteHelper.getAddMoneySummaryScreen());
      } else {
        Get.snackbar(
          'Error',
          controller.errorMessage,
          backgroundColor: Colors.red[100],
          colorText: Colors.red[900],
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to connect to server. Please try again.',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AddMoneyController>(
      builder: (controller) {
        final isButtonEnabled = controller.validateAmount();
        final totalAmount =
            (double.tryParse(controller.amountTextController.text) ?? 0.0) +
            controller.transactionFee;

        return Scaffold(
          backgroundColor: Colors.grey[50],
          appBar: CustomAppBar(title: 'add_money'.tr),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildBankInfoSection(),
                        SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
                        _buildAccountDetailsCard(controller),
                        SizedBox(height: Dimensions.PADDING_SIZE_LARGE),
                        Text(
                          'Enter Amount',
                          style: TextStyle(
                            fontSize: Dimensions.FONT_SIZE_DEFAULT,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
                        _buildAmountInputField(controller, isButtonEnabled),
                        SizedBox(height: Dimensions.PADDING_SIZE_SMALL),
                        Text(
                          'Min: ${controller.minAmount.toStringAsFixed(0)} BDT | Max: ${controller.maxAmount.toStringAsFixed(0)} BDT',
                          style: TextStyle(
                            fontSize: Dimensions.FONT_SIZE_SMALL,
                            color: Colors.grey[600],
                          ),
                        ),
                        SizedBox(height: Dimensions.PADDING_SIZE_LARGE),
                        _buildTransactionSummary(controller, totalAmount),
                        SizedBox(height: Dimensions.PADDING_SIZE_EXTRA_LARGE),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withValues(alpha: 0.2),
                      spreadRadius: 1,
                      blurRadius: 5,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isButtonEnabled && !controller.isNextLoading
                        ? _onContinuePressed
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: PrimaryColor,
                      disabledBackgroundColor: Colors.grey[300],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      elevation: 0,
                    ),
                    child: controller.isNextLoading
                        ? SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Text(
                            'Continue',
                            style: TextStyle(
                              fontSize: Dimensions.FONT_SIZE_DEFAULT,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBankInfoSection() {
    return Container(
      padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.0),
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
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/image/tbl_thumb.png',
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
              'Trust Bank',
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

  Widget _buildAccountDetailsCard(AddMoneyController controller) {
    return Container(
      padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Account Details',
            style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_DEFAULT,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
          _buildDetailRow('Account Number', controller.accountNumber),
          SizedBox(height: Dimensions.PADDING_SIZE_SMALL),
          _buildDetailRow('Account Holder', controller.accountHolderName),
          if (controller.remarks.isNotEmpty) ...[
            SizedBox(height: Dimensions.PADDING_SIZE_SMALL),
            _buildDetailRow('Remarks', controller.remarks),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_SMALL,
              color: Colors.grey[600],
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_SMALL,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAmountInputField(
    AddMoneyController controller,
    bool isButtonEnabled,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.PADDING_SIZE_DEFAULT,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(
          color: isButtonEnabled ? PrimaryColor : Colors.grey[300]!,
          width: isButtonEnabled ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Text(
            'BDT',
            style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_LARGE,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(width: Dimensions.PADDING_SIZE_DEFAULT),
          Expanded(
            child: TextField(
              controller: controller.amountTextController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
              decoration: InputDecoration(
                hintText: '0',
                hintStyle: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionSummary(
    AddMoneyController controller,
    double totalAmount,
  ) {
    final amountText = controller.amountTextController.text;
    final displayAmount = amountText.isEmpty
        ? '0.00'
        : double.parse(amountText).toStringAsFixed(2);

    return Container(
      padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        children: [
          _buildSummaryRow('Amount', displayAmount),
          SizedBox(height: 8),
          _buildSummaryRow(
            'Transaction Fee',
            controller.transactionFee.toStringAsFixed(2),
          ),
          SizedBox(height: 8),
          Divider(thickness: 1),
          SizedBox(height: 8),
          _buildSummaryRow(
            'Total Amount',
            totalAmount.toStringAsFixed(2),
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: Dimensions.FONT_SIZE_DEFAULT,
            color: Colors.black87,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        Text(
          '$value BDT',
          style: TextStyle(
            fontSize: Dimensions.FONT_SIZE_DEFAULT,
            color: Colors.black87,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}

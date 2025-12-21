import 'package:agentapp/controller/add_money_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/models/tbl_add_money_init_response.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class TrnsAddMoneySummaryScreen extends StatelessWidget {
  const TrnsAddMoneySummaryScreen({super.key});

  void _onConfirmPressed(AddMoneyController controller) async {
    if (!controller.acceptTerms) {
      Get.snackbar(
        'Error',
        'Please accept terms and conditions',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
      return;
    }

    if (!controller.validatePin()) {
      Get.snackbar(
        'Error',
        'Please enter your 4-digit PIN',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
      return;
    }

    await _sendOtp(controller);
  }

  Future<void> _sendOtp(AddMoneyController controller) async {
    try {
      final response = await controller.initAddMoney();

      if (response.statusCode == 200) {
        final initResponse = TBLAddMoneyInitResponse.fromJson(response.body);

        Get.toNamed(RouteHelper.getAddMoneyOtpScreen());

        Get.snackbar(
          'Success',
          initResponse.message.isEmpty
              ? 'OTP sent successfully'
              : initResponse.message,
          backgroundColor: Colors.green[100],
          colorText: Colors.green[900],
        );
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
        final totalAmount = controller.amount + controller.transactionFee;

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
                        Text(
                          'Transaction Summary',
                          style: TextStyle(
                            fontSize: Dimensions.FONT_SIZE_LARGE,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
                        _buildInfoCard(
                          title: 'Account Details',
                          items: [
                            InfoItem(
                              'Account Number',
                              controller.accountNumber,
                            ),
                            InfoItem(
                              'Account Holder',
                              controller.accountHolderName,
                            ),
                            if (controller.remarks.isNotEmpty)
                              InfoItem('Remarks', controller.remarks),
                          ],
                        ),
                        SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
                        _buildInfoCard(
                          title: 'Transaction Details',
                          items: [
                            InfoItem(
                              'Add Money Amount',
                              '${controller.amount.toStringAsFixed(2)} BDT',
                            ),
                            InfoItem(
                              'Transaction Fee',
                              '${controller.transactionFee.toStringAsFixed(2)} BDT',
                            ),
                          ],
                        ),
                        SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
                        _buildTotalAmountCard(totalAmount),
                        SizedBox(height: Dimensions.PADDING_SIZE_LARGE),
                        _buildPinInputSection(controller),
                        SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
                        _buildTermsCheckbox(controller),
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
                    onPressed: controller.acceptTerms && !controller.isLoading
                        ? () => _onConfirmPressed(controller)
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: PrimaryColor,
                      disabledBackgroundColor: Colors.grey[300],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      elevation: 0,
                    ),
                    child: controller.isLoading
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
                            'Confirm',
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

  Widget _buildInfoCard({
    required String title,
    required List<InfoItem> items,
  }) {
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
            title,
            style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_DEFAULT,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
          ...items.asMap().entries.map((entry) {
            final isLast = entry.key == items.length - 1;
            return Column(
              children: [
                _buildInfoRow(entry.value.label, entry.value.value),
                if (!isLast) SizedBox(height: Dimensions.PADDING_SIZE_SMALL),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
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
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Widget _buildTotalAmountCard(double totalAmount) {
    return Container(
      padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [PrimaryColor, PrimaryColor.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(10.0),
        boxShadow: [
          BoxShadow(
            color: PrimaryColor.withValues(alpha: 0.3),
            spreadRadius: 1,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Total Amount',
            style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_LARGE,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          Text(
            '${totalAmount.toStringAsFixed(2)} BDT',
            style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPinInputSection(AddMoneyController controller) {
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
            'Enter PIN',
            style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_DEFAULT,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
          TextField(
            controller: controller.pinTextController,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            enableSuggestions: false,
            autocorrect: false,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              hintText: 'Enter your 4-digit PIN',
              counterText: '',
              prefixIcon: Icon(Icons.lock_outline, color: PrimaryColor),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: PrimaryColor, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTermsCheckbox(AddMoneyController controller) {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: controller.acceptTerms,
            onChanged: (value) {
              controller.setTermsAccepted(value ?? false);
            },
            activeColor: PrimaryColor,
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text(
                'I accept the terms and conditions for this transaction',
                style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_SMALL,
                  color: Colors.black87,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class InfoItem {
  final String label;
  final String value;

  InfoItem(this.label, this.value);
}

import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TrnsAddMoneySummaryScreen extends StatefulWidget {
  const TrnsAddMoneySummaryScreen({super.key});

  @override
  State<TrnsAddMoneySummaryScreen> createState() =>
      _TrnsAddMoneySummaryScreenState();
}

class _TrnsAddMoneySummaryScreenState
    extends State<TrnsAddMoneySummaryScreen> {
  bool _acceptTerms = false;
  
  String _accountNumber = '';
  String _accountHolderName = '';
  String _remarks = '';
  double _amount = 0.0;
  double _transactionFee = 0.0;

  @override
  void initState() {
    super.initState();
    
    if (Get.arguments != null) {
      _accountNumber = Get.arguments['accountNumber'] ?? '';
      _accountHolderName = Get.arguments['accountHolderName'] ?? '';
      _remarks = Get.arguments['remarks'] ?? '';
      _amount = Get.arguments['amount'] ?? 0.0;
      _transactionFee = Get.arguments['transactionFee'] ?? 0.0;
    }
  }

  void _onConfirmPressed() {
    if (!_acceptTerms) {
      Get.snackbar(
        'Error',
        'Please accept terms and conditions',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
      return;
    }

    Get.toNamed(RouteHelper.getAddMoneyOtpScreen(), arguments: {
      'accountNumber': _accountNumber,
      'accountHolderName': _accountHolderName,
      'remarks': _remarks,
      'amount': _amount,
      'transactionFee': _transactionFee,
      'totalAmount': _amount + _transactionFee,
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalAmount = _amount + _transactionFee;
    
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: CustomAppBar(
        title: 'add_money'.tr,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Bank Info Section
                    _buildBankInfoSection(),
                    
                    SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
                    
                    // Transaction Summary Title
                    Text(
                      'Transaction Summary',
                      style: TextStyle(
                        fontSize: Dimensions.FONT_SIZE_LARGE,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    
                    SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
                    
                    // Account Details Card
                    _buildInfoCard(
                      title: 'Account Details',
                      items: [
                        InfoItem('Account Number', _accountNumber),
                        InfoItem('Account Holder', _accountHolderName),
                        if (_remarks.isNotEmpty) InfoItem('Remarks', _remarks),
                      ],
                    ),
                    
                    SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
                    
                    // Transaction Details Card
                    _buildInfoCard(
                      title: 'Transaction Details',
                      items: [
                        InfoItem('Add Money Amount', '${_amount.toStringAsFixed(2)} BDT'),
                        InfoItem('Transaction Fee', '${_transactionFee.toStringAsFixed(2)} BDT'),
                      ],
                    ),
                    
                    SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
                    
                    // Total Amount Card (Highlighted)
                    _buildTotalAmountCard(totalAmount),
                    
                    SizedBox(height: Dimensions.PADDING_SIZE_LARGE),
                    
                    // Terms & Conditions Checkbox
                    Container(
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
                            value: _acceptTerms,
                            onChanged: (value) {
                              setState(() {
                                _acceptTerms = value ?? false;
                              });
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
                    ),
                    
                    SizedBox(height: Dimensions.PADDING_SIZE_EXTRA_LARGE),
                  ],
                ),
              ),
            ),
          ),
          
          // Confirm Button at bottom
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
                onPressed: _acceptTerms ? _onConfirmPressed : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: PrimaryColor,
                  disabledBackgroundColor: Colors.grey[300],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  elevation: 0,
                ),
                child: Text(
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
  }

  // Bank Info Section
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
          // Bank Logo
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
            ),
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
          // Bank Name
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

  // Info Card Widget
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

  // Info Row Widget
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

  // Total Amount Card (Highlighted)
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
}

class InfoItem {
  final String label;
  final String value;

  InfoItem(this.label, this.value);
}

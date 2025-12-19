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
  final TextEditingController _amountController = TextEditingController();
  
  bool _isButtonEnabled = false;
  
  final double _minAmount = 100.0;
  final double _maxAmount = 500000.0;
  final double _transactionFee = 0.0;
  
  String _accountNumber = '';
  String _accountHolderName = '';
  String _remarks = '';

  @override
  void initState() {
    super.initState();
    
    if (Get.arguments != null) {
      _accountNumber = Get.arguments['accountNumber'] ?? '';
      _accountHolderName = Get.arguments['accountHolderName'] ?? '';
      _remarks = Get.arguments['remarks'] ?? '';
    }
    
    _amountController.addListener(_validateAmount);
  }

  void _validateAmount() {
    if (!mounted) return;
    
    final text = _amountController.text;
    if (text.isEmpty) {
      setState(() {
        _isButtonEnabled = false;
      });
      return;
    }
    
    final amount = double.tryParse(text);
    setState(() {
      _isButtonEnabled = amount != null && 
                         amount >= _minAmount && 
                         amount <= _maxAmount;
    });
  }

  @override
  void dispose() {
    _amountController.removeListener(_validateAmount);
    _amountController.dispose();
    super.dispose();
  }

  void _onContinuePressed() {
    final amount = double.tryParse(_amountController.text);
    
    if (amount == null) {
      Get.snackbar(
        'Error',
        'Please enter a valid amount',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
      return;
    }
    
    if (amount < _minAmount) {
      Get.snackbar(
        'Error',
        'Minimum amount is ${_minAmount.toStringAsFixed(2)} BDT',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
      return;
    }
    
    if (amount > _maxAmount) {
      Get.snackbar(
        'Error',
        'Maximum amount is ${_maxAmount.toStringAsFixed(2)} BDT',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
      return;
    }

    Get.toNamed(RouteHelper.getAddMoneySummaryScreen(), arguments: {
      'accountNumber': _accountNumber,
      'accountHolderName': _accountHolderName,
      'remarks': _remarks,
      'amount': amount,
      'transactionFee': _transactionFee,
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalAmount = (double.tryParse(_amountController.text) ?? 0.0) + _transactionFee;
    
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
                    
                    // Account Details Card
                    _buildAccountDetailsCard(),
                    
                    SizedBox(height: Dimensions.PADDING_SIZE_LARGE),
                    
                    // Amount Input Section
                    Text(
                      'Enter Amount',
                      style: TextStyle(
                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    
                    SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
                    
                    // Amount Input Field
                    _buildAmountInputField(),
                    
                    SizedBox(height: Dimensions.PADDING_SIZE_SMALL),
                    
                    // Min/Max Amount Info
                    Text(
                      'Min: ${_minAmount.toStringAsFixed(0)} BDT | Max: ${_maxAmount.toStringAsFixed(0)} BDT',
                      style: TextStyle(
                        fontSize: Dimensions.FONT_SIZE_SMALL,
                        color: Colors.grey[600],
                      ),
                    ),
                    
                    SizedBox(height: Dimensions.PADDING_SIZE_LARGE),
                    
                    // Transaction Summary
                    _buildTransactionSummary(totalAmount),
                    
                    SizedBox(height: Dimensions.PADDING_SIZE_EXTRA_LARGE),
                  ],
                ),
              ),
            ),
          ),
          
          // Continue Button at bottom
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
                onPressed: _isButtonEnabled ? _onContinuePressed : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: PrimaryColor,
                  disabledBackgroundColor: Colors.grey[300],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  elevation: 0,
                ),
                child: Text(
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

  // Account Details Card
  Widget _buildAccountDetailsCard() {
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
          _buildDetailRow('Account Number', _accountNumber),
          SizedBox(height: Dimensions.PADDING_SIZE_SMALL),
          _buildDetailRow('Account Holder', _accountHolderName),
          if (_remarks.isNotEmpty) ...[
            SizedBox(height: Dimensions.PADDING_SIZE_SMALL),
            _buildDetailRow('Remarks', _remarks),
          ],
        ],
      ),
    );
  }

  // Detail Row Widget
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

  // Amount Input Field
  Widget _buildAmountInputField() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.PADDING_SIZE_DEFAULT,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(
          color: _isButtonEnabled ? PrimaryColor : Colors.grey[300]!,
          width: _isButtonEnabled ? 2 : 1,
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
              controller: _amountController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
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

  // Transaction Summary
  Widget _buildTransactionSummary(double totalAmount) {
    return Container(
      padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        children: [
          _buildSummaryRow('Amount', 
              _amountController.text.isEmpty 
                  ? '0.00' 
                  : double.parse(_amountController.text).toStringAsFixed(2)),
          SizedBox(height: 8),
          _buildSummaryRow('Transaction Fee', _transactionFee.toStringAsFixed(2)),
          SizedBox(height: 8),
          Divider(thickness: 1),
          SizedBox(height: 8),
          _buildSummaryRow('Total Amount', totalAmount.toStringAsFixed(2), 
              isBold: true),
        ],
      ),
    );
  }

  // Summary Row Widget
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

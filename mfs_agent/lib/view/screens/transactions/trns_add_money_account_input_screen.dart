import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TrnsAddMoneyAccountInputScreen extends StatefulWidget {
  const TrnsAddMoneyAccountInputScreen({super.key});

  @override
  State<TrnsAddMoneyAccountInputScreen> createState() =>
      _TrnsAddMoneyAccountInputScreenState();
}

class _TrnsAddMoneyAccountInputScreenState
    extends State<TrnsAddMoneyAccountInputScreen> {
  final TextEditingController _accountNumberController =
      TextEditingController();
  final TextEditingController _accountHolderNameController =
      TextEditingController();
  final TextEditingController _remarksController = TextEditingController();
  
  bool _saveAccount = false;
  bool _isButtonEnabled = false;

  @override
  void initState() {
    super.initState();
    _accountNumberController.addListener(_validateForm);
    _accountHolderNameController.addListener(_validateForm);
  }

  void _validateForm() {
    if (!mounted) return;
    setState(() {
      _isButtonEnabled = _accountNumberController.text.length >= 2 &&
          _accountHolderNameController.text.length >= 2;
    });
  }

  @override
  void dispose() {
    _accountNumberController.removeListener(_validateForm);
    _accountHolderNameController.removeListener(_validateForm);
    _accountNumberController.dispose();
    _accountHolderNameController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  void _onNextPressed() {
    if (_accountNumberController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter account number',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
      return;
    }
    
    if (_accountHolderNameController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter account holder name',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
      return;
    }

    Get.toNamed(RouteHelper.getAddMoneyAmountEntryScreen(), arguments: {
      'accountNumber': _accountNumberController.text,
      'accountHolderName': _accountHolderNameController.text,
      'remarks': _remarksController.text,
      'saveAccount': _saveAccount,
    });
  }

  @override
  Widget build(BuildContext context) {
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
                    
                    // Subtitle
                    Text(
                      'Enter your Trust Bank account details',
                      style: TextStyle(
                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    
                    SizedBox(height: Dimensions.PADDING_SIZE_LARGE),
                    
                    // Account Number Input
                    _buildInputField(
                      label: 'Account Number',
                      hint: 'Enter account number',
                      controller: _accountNumberController,
                      keyboardType: TextInputType.text,
                      maxLength: 15,
                    ),
                    
                    SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
                    
                    // Account Holder Name Input
                    _buildInputField(
                      label: 'Account Holder Name',
                      hint: 'Enter account holder name',
                      controller: _accountHolderNameController,
                      keyboardType: TextInputType.name,
                      maxLength: 30,
                    ),
                    
                    SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
                    
                    // Remarks Input (Optional)
                    _buildInputField(
                      label: 'Remarks (Optional)',
                      hint: 'Enter purpose/remarks',
                      controller: _remarksController,
                      keyboardType: TextInputType.text,
                      maxLength: 30,
                    ),
                    
                    SizedBox(height: Dimensions.PADDING_SIZE_SMALL),
                    
                    // Save Account Checkbox
                    Row(
                      children: [
                        Checkbox(
                          value: _saveAccount,
                          onChanged: (value) {
                            setState(() {
                              _saveAccount = value ?? false;
                            });
                          },
                          activeColor: PrimaryColor,
                        ),
                        Expanded(
                          child: Text(
                            'Save your account',
                            style: TextStyle(
                              fontSize: Dimensions.FONT_SIZE_DEFAULT,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    SizedBox(height: Dimensions.PADDING_SIZE_EXTRA_LARGE),
                  ],
                ),
              ),
            ),
          ),
          
          // Next Button at bottom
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
                onPressed: _isButtonEnabled ? _onNextPressed : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: PrimaryColor,
                  disabledBackgroundColor: Colors.grey[300],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Next',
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

  // Input Field Widget
  Widget _buildInputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int? maxLength,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: Dimensions.FONT_SIZE_SMALL,
            color: Colors.grey[700],
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLength: maxLength,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: Colors.grey[400],
              fontSize: Dimensions.FONT_SIZE_DEFAULT,
            ),
            filled: true,
            fillColor: Colors.white,
            counterText: '', // Hide character counter
            contentPadding: EdgeInsets.symmetric(
              horizontal: Dimensions.PADDING_SIZE_DEFAULT,
              vertical: Dimensions.PADDING_SIZE_DEFAULT,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: BorderSide(color: PrimaryColor, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

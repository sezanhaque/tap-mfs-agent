import 'package:agentapp/controller/add_money_controller.dart';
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
  bool _saveAccount = false;

  @override
  void initState() {
    super.initState();
    final controller = Get.find<AddMoneyController>();
    controller.accountNumberController.addListener(_validateForm);
    controller.accountHolderNameController.addListener(_validateForm);
  }

  void _validateForm() {
    if (!mounted) return;
    Get.find<AddMoneyController>().update();
  }

  @override
  void dispose() {
    final controller = Get.find<AddMoneyController>();
    controller.accountNumberController.removeListener(_validateForm);
    controller.accountHolderNameController.removeListener(_validateForm);
    super.dispose();
  }

  void _onNextPressed(AddMoneyController controller) {
    if (controller.accountNumberController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter account number',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
      return;
    }

    if (controller.accountHolderNameController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter account holder name',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
      return;
    }

    controller.setAccountDetails(
      accNumber: controller.accountNumberController.text,
      accHolderName: controller.accountHolderNameController.text,
      accRemarks: controller.remarksController.text,
    );

    Get.toNamed(RouteHelper.getAddMoneyAmountEntryScreen());
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AddMoneyController>(
      builder: (controller) {
        final isButtonEnabled =
            controller.accountNumberController.text.length >= 2 &&
            controller.accountHolderNameController.text.length >= 2;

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
                          'Enter your Trust Bank account details',
                          style: TextStyle(
                            fontSize: Dimensions.FONT_SIZE_DEFAULT,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: Dimensions.PADDING_SIZE_LARGE),
                        _buildInputField(
                          label: 'Account Number',
                          hint: 'Enter account number',
                          controller: controller.accountNumberController,
                          keyboardType: TextInputType.text,
                          maxLength: 15,
                        ),
                        SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
                        _buildInputField(
                          label: 'Account Holder Name',
                          hint: 'Enter account holder name',
                          controller: controller.accountHolderNameController,
                          keyboardType: TextInputType.name,
                          maxLength: 30,
                        ),
                        SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
                        _buildInputField(
                          label: 'Remarks (Optional)',
                          hint: 'Enter purpose/remarks',
                          controller: controller.remarksController,
                          keyboardType: TextInputType.text,
                          maxLength: 30,
                        ),
                        SizedBox(height: Dimensions.PADDING_SIZE_SMALL),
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
                    onPressed: isButtonEnabled
                        ? () => _onNextPressed(controller)
                        : null,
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
            counterText: '',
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

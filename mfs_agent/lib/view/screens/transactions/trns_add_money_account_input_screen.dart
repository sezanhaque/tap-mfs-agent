import 'package:agentapp/controller/add_money_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/shadowed_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';

import '../../../helper/ui_utils.dart';
import '../../../util/image_constants.dart';
import '../../commonComponents/footer_button.dart';

class TrnsAddMoneyAccountInputScreen extends StatefulWidget {
  const TrnsAddMoneyAccountInputScreen({super.key});

  @override
  State<TrnsAddMoneyAccountInputScreen> createState() =>
      _TrnsAddMoneyAccountInputScreenState();
}

class _TrnsAddMoneyAccountInputScreenState
    extends State<TrnsAddMoneyAccountInputScreen> {
  final AddMoneyController controller = Get.find<AddMoneyController>();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    controller.resetAccountInputFields();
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

    controller.setAccountDetails(
      accNumber: controller.accountNumberController.text,
      accHolderName:
          'Default Account Holder', // Placeholder since field is not shown
      accRemarks: controller.remarksController.text,
    );

    Get.toNamed(RouteHelper.getAddMoneyAmountEntryScreen());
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
        child: Obx(
          () => FooterButton(
            title: 'next'.tr,
            fontSize: Dimensions.FONT_SIZE_DEFAULT,
            onPress: controller.isAccountInputFormValid.value
                ? () => _onNextPressed(controller)
                : null,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(
          left: AppLeftPadding,
          right: AppRightPadding,
          top: AppRightPadding,
        ),
        child: Column(
          children: [
            _buildBankInfoSection(),
            SpaceVerticalMedium(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: FormBuilder(
                  key: controller.accountInputFormKey,
                  autovalidateMode: AutovalidateMode.disabled,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInputField(
                        formKey: controller.accountInputFormKey,
                        label: 'account_number'.tr,
                        hint: 'account_number_hint'.tr,
                        controller: controller.accountNumberController,
                        formControlName: 'account_number',
                        focusNode: controller.accountNumberFocusNode,
                        validator: controller.accountNumberValidator,
                        inputFormatters:
                            controller.accountNumberInputFormatters,
                        onChange: (val) {
                          controller.onTextInputChange(
                            formControlName: 'account_number',
                            value: val,
                          );
                        },
                        onEditingComplete: () => FocusScope.of(
                          context,
                        ).requestFocus(controller.accountHolderNameFocusNode),
                        keyboardType: TextInputType.text,
                        maxLength: 20,
                        isRequired: true,
                      ),
                      SpaceVerticalMedium(),
                      _buildInputField(
                        formKey: controller.accountInputFormKey,
                        label: 'account_holder_name'.tr,
                        hint: 'account_holder_name_hint'.tr,
                        controller: controller.accountHolderNameController,
                        formControlName: 'account_holder_name',
                        focusNode: controller.accountHolderNameFocusNode,
                        validator: controller.accountHolderNameValidator,
                        inputFormatters:
                            controller.accountHolderNameInputFormatters,
                        onChange: (val) {
                          controller.onTextInputChange(
                            formControlName: 'account_holder_name',
                            value: val,
                          );
                        },
                        keyboardType: TextInputType.text,
                        maxLength: 50,
                        isRequired: true,
                        onEditingComplete: () =>
                            FocusScope.of(context).unfocus(),
                      ),
                      SpaceVerticalMedium(),
                      _buildInputField(
                        formKey: controller.accountInputFormKey,
                        label: 'remarks_optional'.tr,
                        hint: 'remarks_hint'.tr,
                        controller: controller.remarksController,
                        formControlName: 'remarks',
                        focusNode: controller.remarksFocusNode,
                      ),
                      SpaceCustom(100, 0), // Extra space for scrolling
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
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

  Widget _buildInputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required String formControlName,
    required FocusNode focusNode,
    required GlobalKey<FormBuilderState> formKey,
    List<TextInputFormatter>? inputFormatters,
    Function? validator,
    Function? onChange,
    Function? onEditingComplete,
    TextInputType keyboardType = TextInputType.text,
    int? maxLength,
    bool? isRequired = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_SMALL,
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
            ),
            if (isRequired == true)
              Text(
                "*",
                style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_SMALL,
                  color: ErrorColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
        SpaceVerticalMedium(),
        ShadowedTextField(
          formKey: formKey,
          formControlName: formControlName,
          ctrl: controller,
          focusNode: focusNode,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: validator,
          onChange: onChange,
          onEditingComplete: onEditingComplete,
          maxLength: maxLength,
          hintText: hint,
          canEdit: true,
        ),
      ],
    );
  }
}

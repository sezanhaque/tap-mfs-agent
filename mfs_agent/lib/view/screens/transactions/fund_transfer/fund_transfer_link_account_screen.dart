import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';

import '../../../../controller/fund_transfer_controller.dart';
import '../../../../helper/colors_utils.dart';
import '../../../../helper/route_helper.dart';
import '../../../../helper/ui_utils.dart';
import '../../../../util/dimensions.dart';
import '../../../../util/image_constants.dart';
import '../../../commonComponents/custom_app_bar.dart';
import '../../../commonComponents/footer_button.dart';
import '../../../commonComponents/shadowed_text_field.dart';

class FundTransferLinkAccountScreen extends StatefulWidget {
  const FundTransferLinkAccountScreen({super.key});

  @override
  State<FundTransferLinkAccountScreen> createState() =>
      _FundTransferLinkAccountScreen();
}

class _FundTransferLinkAccountScreen
    extends State<FundTransferLinkAccountScreen> {
  final FundTransferController controller = Get.find();

  void _onNextPressed(FundTransferController controller) {
    if (controller.accountNumberController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter account number',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
      return;
    }

    Get.toNamed(RouteHelper.getFundTransferAmountInputScreenRoute());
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
        child: Obx(
          () => FooterButton(
            title: 'next'.tr,
            fontSize: Dimensions.FONT_SIZE_DEFAULT,
            onPress: controller.isLinkAccountInputFormValid.value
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
                  key: controller.linkAccountInputFormKey,
                  autovalidateMode: AutovalidateMode.disabled,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInputField(
                        formKey: controller.linkAccountInputFormKey,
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
                        formKey: controller.linkAccountInputFormKey,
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
                      Obx(
                        () => Row(
                          children: [
                            Checkbox(
                              value: controller.shouldSaveAccount.value,
                              onChanged: (val) =>
                                  controller.shouldSaveAccount.value =
                                      val ?? false,
                              activeColor: PrimaryColor,
                              visualDensity: VisualDensity.compact,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                            GestureDetector(
                              onTap: () => controller.shouldSaveAccount.value =
                                  !controller.shouldSaveAccount.value,
                              child: Text(
                                'save_account'.tr,
                                style: TextStyle(
                                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ),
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
          SizedBox(width: Dimensions.PADDING_SIZE_DEFAULT),
          Expanded(
            child: Text(
              controller.selectedBank?.bankName ?? "",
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

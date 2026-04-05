import 'package:agentapp/controller/token_history_controller.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/view/commonComponents/bottom_widget.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:agentapp/view/commonComponents/shadowed_text_field.dart';
import 'package:agentapp/view/screens/token_history/widgets/token_header_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';

class TokenInputScreen extends StatefulWidget {
  const TokenInputScreen({super.key});

  @override
  TokenInputScreenState createState() => TokenInputScreenState();
}

class TokenInputScreenState extends State<TokenInputScreen> {
  final TokenHistoryController _controller = Get.find<TokenHistoryController>();

  final GlobalKey<FormBuilderState> _formKey = GlobalKey<FormBuilderState>();
  final TextEditingController _meterNumberTextController =
      TextEditingController();

  @override
  void dispose() {
    _meterNumberTextController.dispose();
    super.dispose();
  }

  /// Validate Meter Number
  void _onMeterNumberChange(String value) {
    _meterNumberTextController.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );

    // Clear error when typing
    if (_formKey.currentState?.fields['meterNumber']?.hasError ?? false) {
      _formKey.currentState?.fields['meterNumber']?.reset();
    }
  }

  /// Validate Meter Number
  String? _validateMeterNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "required".tr;
    } else if (value.length > 40) {
      return "not_greater_than".trArgs(['40']);
    } else {
      return null;
    }
  }

  /// On Footer Button Pressed
  ///
  /// If the controller is loading, return null.
  ///
  /// Otherwise, return a function that will call the controller's onInputScreenNextTap method.
  Function? _onFooterButtonPressed() {
    if (_controller.isLoading.value) {
      return null;
    } else {
      return () async {
        if (_formKey.currentState?.saveAndValidate() ?? false) {
          await _controller.onInputScreenNextTap(
            meterNumber: _meterNumberTextController.text.trim(),
            serviceCode: _controller.selectedTokenItem.code!,
          );
        }
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return SafeArea(
      child: Scaffold(
        appBar: CustomAppBar(title: "token_history".tr),
        body: Padding(
          padding: EdgeInsets.only(
            left: AppLeftPadding,
            right: AppLeftPadding,
            top: AppTopPadding,
          ),
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TokenHeaderWidget(controller: _controller),
                SpaceVerticalMedium(),

                /// Meter Number Text Field
                FormBuilder(
                  autovalidateMode: AutovalidateMode.disabled,
                  key: _formKey,
                  child: ShadowedTextField(
                    maxLength: 40,
                    formKey: _formKey,
                    keyboardType: TextInputType.text,
                    formControlName: 'meterNumber',
                    ctrl: _meterNumberTextController,
                    hintText: "meter_number".tr,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9a-zA-Z.]')),
                    ],
                    onChange: (String? value) =>
                        _onMeterNumberChange(value ?? ""),
                    validator: (String? value) => _validateMeterNumber(value),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: BottomWidget(
          children: [
            Obx(
              () => _controller.isLoading.value
                  ? Center(child: CircularProgressIndicator())
                  : FooterButton(
                      title: 'next'.tr,
                      onPress: _onFooterButtonPressed(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

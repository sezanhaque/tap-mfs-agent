import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/services/receipt_service.dart';
import 'package:agentapp/src/shared/helpers/agent_receipt_launcher.dart';
import 'package:agentapp/view/commonComponents/shadowed_dropdown_field.dart';
import 'package:agentapp/view/commonComponents/shadowed_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';

/// Debug-only: requests the receipt of any transaction ID for any implemented
/// service type, to try a receipt layout without a matching statement row.
class ManualReceiptForm extends StatefulWidget {
  const ManualReceiptForm({super.key});

  @override
  State<ManualReceiptForm> createState() => _ManualReceiptFormState();
}

class _ManualReceiptFormState extends State<ManualReceiptForm> {
  static const _service = 'serviceTypeSelector';

  final _formKey = GlobalKey<FormBuilderState>();
  final _idController = TextEditingController();
  final _idFocus = FocusNode();

  /// Each type once, sorted.
  final List<String> _services =
      (ReceiptService.servicesList.expand((m) => m.values).toSet().toList()
        ..sort());

  @override
  void dispose() {
    _idController.dispose();
    _idFocus.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final form = _formKey.currentState!;
    if (!form.saveAndValidate()) return;
    showAgentReceipt(
      transactionId: _idController.text,
      transactionType: form.value[_service] as String,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppLeftPadding,
        10,
        AppRightPadding,
        10,
      ),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: RadiusColor)),
      ),
      child: FormBuilder(
        key: _formKey,
        child: Row(
          children: [
            Expanded(
              child: ShadowedDropDownField(
                validator: FormBuilderValidators.required(
                  errorText: 'required'.tr,
                ),
                formControlName: _service,
                list: [
                  for (final code in _services)
                    DropdownMenuItem(
                      value: code,
                      child: Text(
                        code,
                        style: const TextStyle(color: Colors.black),
                      ),
                    ),
                ],
                hintText: 'services'.tr,
                keyboardType: TextInputType.name,
              ),
            ),
            SpaceHorizontalSmall(),
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 55,
                child: ShadowedTextField(
                  focusNode: _idFocus,
                  ctrl: _idController,
                  keyboardType: TextInputType.text,
                  hintText: 'transaction_id'.tr,
                  formControlName: 'transactionId',
                  validator: FormBuilderValidators.required(
                    errorText: 'required'.tr,
                  ),
                ),
              ),
            ),
            SpaceHorizontalSmall(),
            IconButton.outlined(
              onPressed: _submit,
              tooltip: 'download_receipt'.tr,
              icon: const Icon(Icons.download),
              visualDensity: VisualDensity.compact,
              style: OutlinedButton.styleFrom(
                iconColor: PrimaryColor.withValues(alpha: 0.8),
                minimumSize: const Size(50, 55),
                backgroundColor: Colors.white,
                side: const BorderSide(color: PrimaryColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

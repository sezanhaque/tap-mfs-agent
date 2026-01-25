import 'package:agentapp/controller/utility_bill_dynamic_form_controller.dart';
import 'package:agentapp/controller/utility_bill_controller.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/shadowed_dropdown_field.dart';
import 'package:agentapp/view/commonComponents/shadowed_radio_button.dart';
import 'package:agentapp/view/commonComponents/shadowed_text_field.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';

import '../../services/utility_bill_service.dart';

class UtilityBillDynamicForm extends StatelessWidget {
  const UtilityBillDynamicForm({super.key});

  /// Function to get Text input type
  TextInputType _getInputType(String type) {
    switch (type) {
      case 'text':
        return TextInputType.text;
      case 'multiline':
        return TextInputType.multiline;
      case 'number':
        return TextInputType.number;
      case 'phone':
        return TextInputType.phone;
      case 'datetime':
        return TextInputType.datetime;
      case 'email':
        return TextInputType.emailAddress;
      case 'url':
        return TextInputType.url;
      default:
        return TextInputType.text;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = UtilityBillController.instance;

    final UtilityBillDynamicFormController formController = Get.put(
      UtilityBillDynamicFormController(fieldList: controller.fieldList),
    );
    List<Widget> formFields = [];

    for (var field in formController.fieldList) {
      final parsedPattern = parsePattern(field.regex);
      final minLength = parsedPattern["minLength"];
      final maxLength = parsedPattern["maxLength"];
      final charPattern = parsedPattern["charPattern"];

      if (field.type == enumToString(value: UTILITY_BILL_FIELD_TYPES.text)) {
        formFields.add(
          Column(
            children: [
              ShadowedTextField(
                hintText: field.label,
                formControlName: field.name,
                ctrl: formController.controllers[field.name],
                focusNode: formController.focusNodes[field.name],
                maxLength: int.parse(field.maxLen),
                keyboardType: _getInputType(field.dataType),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(charPattern)),
                ],
                validator: FormBuilderValidators.compose([
                  if (field.required)
                    FormBuilderValidators.required(errorText: "required".tr),
                  FormBuilderValidators.minLength(
                    minLength,
                    errorText: 'Minimum $minLength characters required',
                  ),
                  FormBuilderValidators.maxLength(
                    maxLength,
                    errorText: 'Maximum $maxLength characters allowed',
                  ),
                ]),
                onChange: (value) {
                  print("on change value: $value");
                  formController.controllers[field.name]!.value =
                      TextEditingValue(
                        text: value,
                        selection: TextSelection(
                          baseOffset: value.length,
                          extentOffset: value.length,
                        ),
                      );

                  controller.updateFieldValue(field.name, value);
                  if (formController
                      .formKey
                      .currentState!
                      .fields[field.name]!
                      .hasError) {
                    formController.formKey.currentState!.fields[field.name]!
                        .validate();
                    formController.update();
                  }
                },
              ),
              SpaceVerticalMedium(),
            ],
          ),
        );
      } else if (field.type ==
          enumToString(value: UTILITY_BILL_FIELD_TYPES.select)) {
        final currentValue = controller.getFieldValue(field.name);
        final dropdownItems = field.options.map((option) {
          return DropdownMenuItem<String>(
            value: option.value.toString(),
            child: Text(
              option.name.toString(),
              style: TextStyle(color: Colors.black),
            ),
          );
        }).toList();

        formFields.add(
          Column(
            children: [
              ShadowedDropDownField(
                hintText: field.hint,
                formControlName: field.name,
                isError: formController.checkFieldHasError(field.name),
                ctrl: formController.controllers[field.name],
                focusNode: formController.focusNodes[field.name],
                list: dropdownItems,
                value:
                    dropdownItems.any((item) => item.value == currentValue) ==
                        true
                    ? currentValue
                    : null,
                validator: field.required
                    ? FormBuilderValidators.required(errorText: "required".tr)
                    : null,
                onChange: (value) {
                  controller.updateFieldValue(field.name, value);
                  if (formController
                      .formKey
                      .currentState!
                      .fields[field.name]!
                      .hasError) {
                    formController.formKey.currentState!.fields[field.name]!
                        .validate();
                    formController.update();
                  }
                },
              ),
              SpaceVerticalMedium(),
            ],
          ),
        );
      } else if (field.type ==
          enumToString(value: UTILITY_BILL_FIELD_TYPES.noficationWidget)) {
        formFields.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Column(
              children: [
                LayoutBuilder(
                  builder:
                      (BuildContext lcontext, BoxConstraints lconstraints) =>
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: BillUserType.values
                                .map(
                                  (e) => ShadowedRadioButton(
                                    width: ((lconstraints.maxWidth) / 2) - 12.5,
                                    leadingImagePath: e.index == 0
                                        ? ImageConstants.USER
                                        : ImageConstants.USERS,
                                    text: e.toString().split('.')[1].tr,
                                    value: e.index,
                                    groupValue: controller.selectedBillUserType,
                                    onChange: (value) => controller
                                        .updateSelectedBillUserType(value),
                                  ),
                                )
                                .toList(),
                          ),
                ),
                SpaceVerticalMedium(),
                controller.selectedBillUserType == BillUserType.Other.index
                    ? ShadowedTextField(
                        hintText: field.label,
                        formControlName: field.name,
                        ctrl: formController.controllers[field.name],
                        focusNode: formController.focusNodes[field.name],
                        maxLength: 11,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                        ],
                        validator: (value) {
                          if (field.required &&
                              (value == null || value.trim() == "")) {
                            return "required".tr;
                          } else if (!AppConstants.BD_PHONE_REGEX.hasMatch(
                            value ?? "",
                          )) {
                            return "invalid_phone_message".tr;
                          } else {
                            return null;
                          }
                        },
                        onChange: (value) {
                          formController.controllers[field.name]!.value =
                              TextEditingValue(
                                text: value,
                                selection: TextSelection(
                                  baseOffset: value.length,
                                  extentOffset: value.length,
                                ),
                              );

                          controller.updateFieldValue(field.name, value);
                          if (formController
                              .formKey
                              .currentState!
                              .fields[field.name]!
                              .hasError) {
                            formController
                                .formKey
                                .currentState!
                                .fields[field.name]!
                                .validate();
                            formController.update();
                          }
                        },
                      )
                    : SizedBox.shrink(),
              ],
            ),
          ),
        );
      } else if (field.type ==
          enumToString(value: UTILITY_BILL_FIELD_TYPES.prepaidWidget)) {
        controller.isPrepaidWidgetEnabled = true;
        controller.prepaidWidgetKey = field.name;
      }
    }

    return SingleChildScrollView(
      child: FormBuilder(
        key: formController.formKey,
        autovalidateMode: AutovalidateMode.disabled,
        child: Column(children: formFields),
      ),
    );
  }
}

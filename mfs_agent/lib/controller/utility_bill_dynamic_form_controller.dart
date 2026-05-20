import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/models/utility_bill/ub_dynamic_field_model.dart';
import 'package:agentapp/services/utility_bill_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';

/// Dynamic Form Controller to generate input fields dynamically on runtime.
///
/// We've separated this from "trnsController" so that we can manage memory efficiently.
///
/// It will generate input fields depending on "fieldLists".
///
/// We need unique TextEditingController, FocusNode for each input field.
///
/// FocusNode is needed when user tries to interact with that field.
///
/// @author: Sayedul Haque Sarker
///
/// @email: sezansarker@gmail.com
class UtilityBillDynamicFormController extends GetxController {
  List<UbDynamicFieldModel> fieldList = [];

  final Map<String, TextEditingController> controllers = {};
  final Map<String, FocusNode> focusNodes = {};
  final GlobalKey<FormBuilderState> formKey = GlobalKey<FormBuilderState>();

  UtilityBillDynamicFormController({required this.fieldList}) : super();

  /// Get the instance of the controller from anywhere in the app.
  static UtilityBillDynamicFormController get instance =>
      Get.find<UtilityBillDynamicFormController>();

  @override
  void onInit() {
    super.onInit();

    /// Initialize TextEditingController and FocusNode for each field.
    for (var field in fieldList) {
      controllers[field.name] = TextEditingController();
      focusNodes[field.name] = FocusNode();
    }

    /// amountInputWidget contains two implicit sub-fields: "amount" and "surcharge".
    /// "amount" shares the same name as the field itself so it is already created above.
    /// "surcharge" is not in fieldList, so we create it explicitly here.
    final hasAmountInputWidget = fieldList.any(
      (field) =>
          field.type ==
          enumToString(value: UTILITY_BILL_FIELD_TYPES.amountInputWidget),
    );
    if (hasAmountInputWidget) {
      controllers["surcharge"] = TextEditingController();
      focusNodes["surcharge"] = FocusNode();
    }
  }

  @override
  void onClose() {
    controllers.forEach((key, controller) => controller.dispose());
    focusNodes.forEach((key, focusNode) => focusNode.dispose());
    super.onClose();
  }

  /// Function to check if the field has any error.
  bool checkFieldHasError(String formControlName) {
    final currentState = formKey.currentState;

    if (currentState != null &&
        currentState.fields.containsKey(formControlName)) {
      return currentState.fields[formControlName]?.hasError ?? false;
    }

    return false;
  }
}

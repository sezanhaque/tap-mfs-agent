import 'package:agentapp/models/utility_bill/utility_bill_dynamic_field_model.dart';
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
  List<UtilityBillDynamicFieldModel> fieldList = [];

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
    fieldList.forEach((field) {
      controllers[field.name] = TextEditingController();
      focusNodes[field.name] = FocusNode();
    });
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

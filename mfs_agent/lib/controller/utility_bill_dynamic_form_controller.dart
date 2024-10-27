import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/models/institute/institute_config_data_model.dart';
import 'package:agentapp/models/utility_bill/utility_bill_dynamic_field_model.dart';
import 'package:agentapp/util/app_enums.dart';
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
/// @email: sezansarker@gmail.com
class UtilityBillDynamicFormController extends GetxController {
  List<UtilityBillDynamicFieldModel> fieldList = [];

  final Map<String, TextEditingController> controllers = {};
  final Map<String, FocusNode> focusNodes = {};
  final GlobalKey<FormBuilderState> formKey = GlobalKey<FormBuilderState>();

  UtilityBillDynamicFormController({required this.fieldList});

  @override
  void onInit() {
    super.onInit();

    /// Initialize
    for (var field in fieldList) {
      if (field.type == enumToString(value: FIELD_TYPES.text)) {
        controllers[field.name] = TextEditingController();
        focusNodes[field.name] = FocusNode();
      } else if (field.type == enumToString(value: FIELD_TYPES.select)) {
      } else if (field.type ==
          enumToString(value: FIELD_TYPES.noficationWidget)) {
        controllers[field.name] = TextEditingController();
        focusNodes[field.name] = FocusNode();
      }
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

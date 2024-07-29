import 'package:agentapp/controller/institute_controller.dart';
import 'package:agentapp/models/institute_config_data_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';

class FormController extends GetxController {
  List<FieldList> fieldList = [];

  final Map<String, TextEditingController> controllers = {};
  final Map<String, FocusNode> focusNodes = {};
  final Map<String, String> selectedValues = {};
  final GlobalKey<FormBuilderState> formKey = GlobalKey<FormBuilderState>();
  InstituteController instituteController = Get.find<InstituteController>();

  @override
  void onInit() {
    super.onInit();
    fieldList = instituteController.fieldList;

    for (var field in fieldList) {
      if (field.type == 'text') {
        controllers[field.name] = TextEditingController();
        focusNodes[field.name] = FocusNode();
      } else if (field.type == 'select') {
        selectedValues[field.name] = "";
      } else if (field.type == 'noficationWidget') {
        controllers[field.name] = TextEditingController();
        focusNodes[field.name] = FocusNode();
        selectedValues[field.name] = "";
      }
    }
  }

  @override
  void onClose() {
    // instituteController.selectedValues = selectedValues;
    controllers.forEach((key, controller) => controller.dispose());
    focusNodes.forEach((key, focusNode) => focusNode.dispose());
    super.onClose();
  }

  bool checkFieldHasError(String formControlName) {
    if (formKey.currentState != null &&
        formKey.currentState.fields != null &&
        formKey.currentState.fields.containsKey(formControlName)) {
      return formKey?.currentState?.fields[formControlName]?.hasError;
    }
    print('here');
    return false;
  }
}

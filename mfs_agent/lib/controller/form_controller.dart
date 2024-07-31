import 'package:agentapp/controller/institute_controller.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/models/institute_config_data_model.dart';
import 'package:agentapp/util/app_enums.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';

class FormController extends GetxController {
  List<FieldList> fieldList = [];

  final Map<String, TextEditingController> controllers = {};
  final Map<String, FocusNode> focusNodes = {};
  final GlobalKey<FormBuilderState> formKey = GlobalKey<FormBuilderState>();

  FormController({@required this.fieldList});

  @override
  void onInit() {
    super.onInit();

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
    if (formKey.currentState != null &&
        formKey.currentState.fields != null &&
        formKey.currentState.fields.containsKey(formControlName)) {
      return formKey?.currentState?.fields[formControlName]?.hasError;
    }
    return false;
  }
}

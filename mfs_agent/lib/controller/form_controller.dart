import 'package:agentapp/controller/institute_controller.dart';
import 'package:agentapp/models/institute_config_data_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FormController extends GetxController {
  List<FieldList> fieldList = [];

  final Map<String, TextEditingController> controllers = {};
  final Map<String, FocusNode> focusNodes = {};
  final Map<String, String> selectedValues = {};

  @override
  void onInit() {
    super.onInit();
    InstituteController instituteController = Get.find<InstituteController>();
    fieldList = instituteController.fieldList;

    for (var field in fieldList) {
      if (field.type == 'text') {
        controllers[field.name] = TextEditingController();
        focusNodes[field.name] = FocusNode();
      } else if (field.type == 'select') {
        selectedValues[field.name] = "";
      }
    }
  }

  @override
  void onClose() {
    controllers.forEach((key, controller) => controller.dispose());
    focusNodes.forEach((key, focusNode) => focusNode.dispose());
    super.onClose();
  }
}

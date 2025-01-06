import 'dart:developer';

import 'package:agentapp/factory/utility_bill/interfaces/i_utility_bill.dart';
import 'package:agentapp/factory/utility_bill/utility_bill_annotation.dart';
import 'package:agentapp/factory/utility_bill/utility_bill_reflector.dart';
import 'package:agentapp/services/utility_bill_service.dart';

final Map<String, IUtilityBill> utilityBillMap = {};

void buildUtilityBillMap() {
  log("Building utility bill map", name: "UtilityBill");
  
  // Initialize reflection
  utilityBillReflector.annotatedClasses.forEach((classMirror) {
    // Find the annotation
    final annotation = classMirror.metadata.firstWhere(
      (meta) => meta is UtilityBillAnnotation,
    ) as UtilityBillAnnotation;

    // Create an instance of the class
    final instance = classMirror.newInstance("", []) as IUtilityBill;

    // Map the service keys to the instance
    for (final key in annotation.serviceKeys) {
      utilityBillMap[key] = instance;
    }
  });
}

/// Finds the corresponding `UTILITY_BILL_TYPE` for a given key
IUtilityBill? findUtilityBillType(String key) {
  // Ensure the map is populated
  if (utilityBillMap.isEmpty) {
    buildUtilityBillMap();
  }

  // Lookup the key
  final utilityBill = utilityBillMap[key];
  if (utilityBill == null) return null;

  // Get the annotation
  // final classMirror = utilityBillReflector.reflectType(utilityBill.runtimeType);
  // final annotation =
  //     classMirror.metadata.firstWhere((meta) => meta is UtilityBillAnnotation)
  //         as UtilityBillAnnotation;

  // return annotation.type;

  return utilityBill;
}

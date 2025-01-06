import 'package:agentapp/services/utility_bill_service.dart';

/// Annotation for marking utility bill classes
class UtilityBillAnnotation {
  final UTILITY_BILL_TYPE type;
  final List<String> serviceKeys;

  const UtilityBillAnnotation({required this.type, required this.serviceKeys});
}

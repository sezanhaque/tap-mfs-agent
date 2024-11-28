import 'package:agentapp/entities/insurance_utility_bill.dart';
import 'package:agentapp/factory/interfaces/i_utility_bill.dart';
import 'package:agentapp/util/app_enums.dart';

class UtilityBillFactory {
  static IUtilityBill createUtilityBill(UTILITY_BILL_TYPE type) {
    switch (type) {
      case UTILITY_BILL_TYPE.INSURANCE:
        return InsuranceUtilityBill();
      default:
        throw Exception("Invalid UtilityType");
    }
  }
}

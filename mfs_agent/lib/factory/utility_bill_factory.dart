import 'package:agentapp/entities/insurance_utility_bill.dart';
import 'package:agentapp/entities/internet_utility_bill.dart';
import 'package:agentapp/factory/interfaces/i_utility_bill.dart';
import 'package:agentapp/util/app_enums.dart';

/// Factory class to create UtilityBill objects based on the type of utility bill.
///
/// @author: Sayedul Haque Sarker
///
/// @email: sezansarker@gmail.com
class UtilityBillFactory {
  static IUtilityBill create(UTILITY_BILL_TYPE type) {
    switch (type) {
      case UTILITY_BILL_TYPE.INSURANCE:
        return InsuranceUtilityBill();
      case UTILITY_BILL_TYPE.INTERNET:
        return InternetUtilityBill();
      default:
        throw Exception("Invalid UtilityType");
    }
  }
}

import 'package:agentapp/factory/utility_bill/entities/gas_utility_bill.dart';
import 'package:agentapp/factory/utility_bill/entities/govt_utility_bill.dart';
import 'package:agentapp/factory/utility_bill/entities/insurance_utility_bill.dart';
import 'package:agentapp/factory/utility_bill/entities/internet_utility_bill.dart';
import 'package:agentapp/factory/utility_bill/entities/water_utility_bill.dart';
import 'package:agentapp/factory/utility_bill/interfaces/i_utility_bill.dart';
import 'package:agentapp/services/utility_bill_service.dart';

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
      case UTILITY_BILL_TYPE.GAS:
        return GasUtilityBill();
      case UTILITY_BILL_TYPE.GOVT:
        return GovtUtilityBill();
      case UTILITY_BILL_TYPE.WATER:
        return WaterUtilityBill();
      default:
        throw Exception("Invalid UtilityType");
    }
  }
}

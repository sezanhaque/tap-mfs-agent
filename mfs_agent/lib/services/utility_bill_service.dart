import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

/// Class to handle utility bill related operations.
///
/// This class is a singleton class.
///
/// It provides methods to get (based on the transaction type):
/// - the app bar title,
/// - search bar header name,
/// - search bar hint text,
/// - header name
class UtilityBillService {
  /// Singleton instance of UtilityBillService.
  static final UtilityBillService _instance = UtilityBillService._internal();
  UtilityBillService._internal();

  /// Method to get the instance of UtilityBillService.
  factory UtilityBillService() {
    return _instance;
  }

  /// Method to get the app bar title based on the transaction type.
  static String getAppBarTitle(
      {required int type, String overWriteTitle = ""}) {
    if (type == TrnsType.Insurance.index) return "insurance_payment".tr;

    overWriteTitle = "utility_bill".tr;
    return overWriteTitle;
  }

  /// Method to get the search bar header name based on the transaction type.
  static String getSearchBarHeaderName(
      {required int type, String overWriteName = ""}) {
    if (type == TrnsType.Insurance.index)
      return "search_insurance_company_name".tr;

    overWriteName = "utility_bill".tr;
    return overWriteName;
  }

  /// Method to get search bar hint text based on the transaction type.
  static String getSearchBarHintText(
      {required int type, String overWriteName = ""}) {
    if (type == TrnsType.Insurance.index)
      return "insurance_company_name_hint".tr;

    return overWriteName;
  }

  /// Method to get header name based on the transaction type.
  static String getHeaderName({required int type, String overWriteName = ""}) {
    if (type == TrnsType.Insurance.index) return "all_insurance_companies".tr;

    return overWriteName;
  }
}

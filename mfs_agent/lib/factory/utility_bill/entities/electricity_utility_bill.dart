import 'package:agentapp/factory/utility_bill/interfaces/i_utility_bill.dart';
import 'package:agentapp/services/utility_bill_service.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

/// This class represents the water utility bill entity.
///
/// It implements the IUtilityBill interface.
///
/// It contains all the necessary properties and methods to represent an water utility bill.
///
/// @author: Sayedul Haque Sarker
///
/// @email: sezansarker@gmail.com
class ElectricityUtilityBill implements IUtilityBill {
  @override
  UTILITY_BILL_TYPE get type => UTILITY_BILL_TYPE.ELECTRICITY;

  @override
  String get billerCode => "ELECTRICITY";

  @override
  String get appBarTitle => "electricity".tr;

  @override
  String get searchBarHeaderName => "search_company".tr;

  @override
  String get searchBarHintText => "type_company_name_code".tr;

  @override
  String get getServiceNameForRequestApi => "/electricity";

  @override
  List<int> get inputAmounts => [200, 500, 1000, 2000];

  @override
  String get inputAmountsFooterButtonText => "pay_bill".tr;

  @override
  String get infoTitle => "billing_information".tr;

  @override
  String confirmScreenFooterButtonText(
      {required bool shouldGoToInputAmountsScreen}) {
    return shouldGoToInputAmountsScreen ? "next".tr : "pay_bill".tr;
  }

  @override
  String get successDialogDescriptionText =>
      "${'electricity'.tr} ${'payment_collected_successfully'.tr}";
}

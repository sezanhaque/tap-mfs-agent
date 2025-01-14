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
class WaterUtilityBill implements IUtilityBill {
  @override
  UTILITY_BILL_TYPE get type => UTILITY_BILL_TYPE.WATER;

  @override
  String get billerCode => "WATER";

  @override
  String get appBarTitle => "water_payment".tr;

  @override
  String get searchBarHeaderName => "search_water_company".tr;

  @override
  String get searchBarHintText => "water_company_name_hint".tr;

  @override
  String get getServiceNameForRequestApi => "/water";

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
      "${'internet'.tr} ${'payment_collected_successfully'.tr}";
}

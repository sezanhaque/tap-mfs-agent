import 'package:agentapp/factory/utility_bill/interfaces/i_utility_bill.dart';
import 'package:agentapp/factory/utility_bill/utility_bill_annotation.dart';
import 'package:agentapp/factory/utility_bill/utility_bill_reflector.dart';
import 'package:agentapp/services/utility_bill_service.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

/// This class represents the internet utility bill entity.
///
/// It implements the IUtilityBill interface.
///
/// It contains all the necessary properties and methods to represent an internet utility bill.
///
/// @author: Sayedul Haque Sarker
///
/// @email: sezansarker@gmail.com
@utilityBillReflector
@UtilityBillAnnotation(type: UTILITY_BILL_TYPE.INTERNET, serviceKeys: ['Internet', 'ইন্টারনেট'])
class InternetUtilityBill implements IUtilityBill {
  @override
  UTILITY_BILL_TYPE get type => UTILITY_BILL_TYPE.INTERNET;

  @override
  String get billerCode => "ISP";

  @override
  String get appBarTitle => "internet_payment".tr;

  @override
  String get searchBarHeaderName => "search_internet_company".tr;

  @override
  String get searchBarHintText => "internet_company_name_hint".tr;

  @override
  String get getServiceNameForRequestApi => "/internet";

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

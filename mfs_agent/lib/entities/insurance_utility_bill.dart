import 'package:agentapp/factory/utility_bill/interfaces/i_utility_bill.dart';
import 'package:agentapp/factory/utility_bill/utility_bill_annotation.dart';
import 'package:agentapp/factory/utility_bill/utility_bill_reflector.dart';
import 'package:agentapp/services/utility_bill_service.dart';
import 'package:get/get.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

/// This class is responsible for handling the Insurance Utility Bill.
///
/// It implements the IUtilityBill interface and provides all the necessary details
///
/// It also provides the necessary methods to handle the UI and business logic of the Insurance Utility Bill.
///
/// @author: Sayedul Haque Sarker
///
/// @email: sezansarker@gmail.com
@utilityBillReflector
@UtilityBillAnnotation(type: UTILITY_BILL_TYPE.INSURANCE, serviceKeys: ["INSURANCE"])
class InsuranceUtilityBill implements IUtilityBill {
  @override
  UTILITY_BILL_TYPE get type => UTILITY_BILL_TYPE.INSURANCE;

  @override
  String get billerCode => "INSURANCE";

  @override
  String get appBarTitle => "insurance_payment".tr;

  @override
  String get searchBarHeaderName => "search_insurance_company".tr;

  @override
  String get searchBarHintText => "insurance_company_name_hint".tr;

  @override
  String get getServiceNameForRequestApi => "/insurance";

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
      "${'insurance'.tr} ${'payment_collected_successfully'.tr}";
}

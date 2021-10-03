import "package:get/get_utils/src/extensions/internacionalization.dart";

enum TrnsType {
  NIDFees,
  CashIn,
  Institution,
  Insurance,
  Utilities,
  DescoPrepaid
}
enum UtilityType {
  DPDC,
  CashIn,
  Institution,
  Insurance,
  Utilities,
  DescoPrepaid
}
enum BillUserType { Self, Other }
String getTrnsAppBarTitle(int transactionType) {
  if (transactionType == TrnsType.NIDFees.index)
    return "nid_fees".tr;
  else if (transactionType == TrnsType.CashIn.index)
    return "cash_in".tr;
  else if (transactionType == TrnsType.Institution.index)
    return "institution_bill".tr;
  else if (transactionType == TrnsType.Insurance.index)
    return "insurance_payment".tr;
  return "Transaction";
}

String getTrnsFeeType(int transactionType) {
  if (transactionType == TrnsType.NIDFees.index)
    return "NID";
  else if (transactionType == TrnsType.CashIn.index) return "DP";
  return "";
}

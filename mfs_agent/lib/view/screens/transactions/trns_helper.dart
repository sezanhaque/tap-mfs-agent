import 'package:flutter/cupertino.dart';
import "package:get/get_utils/src/extensions/internacionalization.dart";

enum TrnsType {
  NIDFees,
  CashIn,
  Institution,
  Insurance,
  Utilities,
  DPDCPostPaid,
  DESCOPrePaid,
  DESCOPostPaid,
  PolliBidyutPrePaid,
  B2BREFUND,
  MerchantPayment,
}

enum BillUserType { Self, Other }
String getTrnsAppBarTitle(
    {@required int transactionType, String overWriteTitle = ''}) {
  // if (overWriteTitle != '') return overWriteTitle;
  if (transactionType == TrnsType.NIDFees.index)
    return "nid_fees".tr;
  else if (transactionType == TrnsType.CashIn.index)
    return "cash_in".tr;
  else if (transactionType == TrnsType.Institution.index)
    return "institution_bill".tr;
  else if (transactionType == TrnsType.Insurance.index)
    return "insurance_payment".tr;
  else if (transactionType == TrnsType.B2BREFUND.index)
    return "refund".tr;
  else if (transactionType == TrnsType.PolliBidyutPrePaid.index)
    return "polli_bidyut_prepaid".tr;
  else if (transactionType == TrnsType.MerchantPayment.index)
    return "merchant_payment".tr;
  return overWriteTitle;
}

String getTrnsFeeType(int transactionType) {
  if (transactionType == TrnsType.NIDFees.index)
    return "NID";
  else if (transactionType == TrnsType.CashIn.index) return "DP";
  return "";
}

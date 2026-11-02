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
  REBPrepaid,
  REBPostpaid,
  B2BREFUND,
  MerchantPayment,
  NESCOPrepaid,
  NESCOPostpaid,
  WASADE,
  WASAKE,
  BAKHRE,
  JALGE,
  PASGE,
  LNTXE,
  WZPDCE,
  BPDBPR,
  DPDCPrePaid,
  KGDCL,
}

/// Analytics-safe name for the route's trnsType index string; never throws.
String trnsTypeName(String? index) {
  final i = int.tryParse(index ?? '');
  return i != null && i >= 0 && i < TrnsType.values.length
      ? TrnsType.values[i].name
      : 'Unknown';
}

enum BillUserType { Self, Other }

String? getTrnsAppBarTitle({
  required int? transactionType,
  String? overWriteTitle = '',
}) {
  // if (overWriteTitle != '') return overWriteTitle;
  if (transactionType == TrnsType.NIDFees.index) {
    return "nid_fees".tr;
  } else if (transactionType == TrnsType.CashIn.index) {
    return "cash_in".tr;
  } else if (transactionType == TrnsType.Institution.index) {
    return "institution_bill".tr;
  } else if (transactionType == TrnsType.Insurance.index) {
    return "insurance_payment".tr;
  } else if (transactionType == TrnsType.B2BREFUND.index) {
    return "refund".tr;
  } else if (transactionType == TrnsType.REBPrepaid.index) {
    return "REBPrepaid".tr;
  } else if (transactionType == TrnsType.MerchantPayment.index) {
    return "b2b_collection".tr;
  }
  return overWriteTitle;
}

String getTrnsFeeType(int transactionType) {
  if (transactionType == TrnsType.NIDFees.index) {
    return "NID";
  } else if (transactionType == TrnsType.CashIn.index) {
    return "DP";
  }
  return "";
}

enum ResponseType { success, info, error }

extension ParseToString on ResponseType {
  String get() {
    return toString().split('.').last;
  }
}

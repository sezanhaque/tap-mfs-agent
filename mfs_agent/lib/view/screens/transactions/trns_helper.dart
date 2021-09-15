enum TrnsType { NIDFees, CashIn, Institution, paused }
enum BillUserType { Self, Other }
String getTrnsAppBarTitle(int transactionType) {
  if (transactionType == TrnsType.NIDFees.index)
    return "Nid Fees";
  else if (transactionType == TrnsType.CashIn.index) return "Cash In";
  return "Transaction";
}

String getTrnsFeeType(int transactionType) {
  if (transactionType == TrnsType.NIDFees.index)
    return "NID";
  else if (transactionType == TrnsType.CashIn.index) return "DP";
  return "";
}

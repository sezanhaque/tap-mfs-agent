enum TrnsType { NIDFees, CashIn, stopped, paused }
enum BillUserType { Self, Other }
String getTrnsAppBarTitle(int transactionType) {
  if (transactionType == TrnsType.NIDFees.index)
    return "Nid Fees";
  else if (transactionType == TrnsType.CashIn.index) return "Cash In";
  return "Transaction";
}

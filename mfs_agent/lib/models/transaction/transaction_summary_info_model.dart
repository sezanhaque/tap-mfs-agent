class TransactionSummaryInfoModel {
  TransactionSummaryInfoModel({
    String? toAccountHolderText,
    required this.toAccountHolderValue,
    String? accountNumberText,
    required this.accountNumberValue,
    this.transactionId
  }) : toAccountHolderText = toAccountHolderText ?? "to",
       accountNumberText = accountNumberText ?? "account_number";

  final String? toAccountHolderText;
  final String toAccountHolderValue;
  final String? accountNumberText;
  final String accountNumberValue;
  final String? transactionId;
}

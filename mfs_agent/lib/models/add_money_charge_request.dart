class AddMoneyChargeRequest {
  final String amount;
  final String bankCode;

  AddMoneyChargeRequest({
    required this.amount,
    required this.bankCode,
  });

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'bankCode': bankCode,
    };
  }
}

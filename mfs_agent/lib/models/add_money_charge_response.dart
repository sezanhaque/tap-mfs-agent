class AddMoneyChargeResponse {
  final String transactionFee;

  AddMoneyChargeResponse({
    required this.transactionFee,
  });

  factory AddMoneyChargeResponse.fromJson(Map<String, dynamic> json) {
    return AddMoneyChargeResponse(
      transactionFee: json['transactionFee']?.toString() ?? '0',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'transactionFee': transactionFee,
    };
  }
}

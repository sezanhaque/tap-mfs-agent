class TBLAddMoneyCompleteRequest {
  final String? transactionId;
  final String otp;

  TBLAddMoneyCompleteRequest({
    required this.transactionId,
    required this.otp,
  });

  Map<String, dynamic> toJson() {
    return {
      'transactionId': transactionId,
      'otp': otp,
    };
  }
}

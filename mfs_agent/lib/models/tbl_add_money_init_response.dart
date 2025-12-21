class TBLAddMoneyInitResponse {
  final String message;
  final String redirectUrl;
  final String transactionId;
  final bool redirect;

  TBLAddMoneyInitResponse({
    required this.message,
    required this.redirectUrl,
    required this.transactionId,
    required this.redirect,
  });

  factory TBLAddMoneyInitResponse.fromJson(Map<String, dynamic> json) {
    return TBLAddMoneyInitResponse(
      message: json['message']?.toString() ?? '',
      redirectUrl: json['redirectUrl']?.toString() ?? '',
      transactionId: json['transactionId']?.toString() ?? '',
      redirect: json['redirect'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'redirectUrl': redirectUrl,
      'transactionId': transactionId,
      'redirect': redirect,
    };
  }
}

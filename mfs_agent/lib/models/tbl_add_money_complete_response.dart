class TBLAddMoneyCompleteResponse {
  final String message;

  TBLAddMoneyCompleteResponse({
    required this.message,
  });

  factory TBLAddMoneyCompleteResponse.fromJson(Map<String, dynamic> json) {
    return TBLAddMoneyCompleteResponse(
      message: json['message']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
    };
  }
}

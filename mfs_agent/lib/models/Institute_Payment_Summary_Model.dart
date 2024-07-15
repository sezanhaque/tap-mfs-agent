class InstitutePaymentSummaryModel {
  InstitutePaymentSummaryModel({
    this.transactionId,
    this.billAmount,
    this.code,
    this.accountNumber,
    this.billNumber,
    this.key1,
    this.notificationNumber,
    this.key2,
    this.hasCustomAmount,
  });

  final String transactionId;
  final String billAmount;
  final String code;
  final String accountNumber;
  final String billNumber;
  final String key1;
  final String key2;
  final String notificationNumber;
  final String hasCustomAmount;

  factory InstitutePaymentSummaryModel.fromJson(Map<String, dynamic> json) {
    return InstitutePaymentSummaryModel(
      transactionId: json["transactionId"] ?? "",
      billAmount: json["billAmount"] ?? 0,
      code: json["code"] ?? "",
      accountNumber: json["accountNumber"] ?? "",
      billNumber: json["billNumber"] ?? "",
      key1: json["key1"] ?? "",
      key2: json["key2"] ?? "",
      notificationNumber: json["notificationNumber"] ?? "",
      hasCustomAmount: json["hasCustomAmount"] ?? "",
    );
  }

  Map<String, dynamic> toJson() => {
        "transactionId": transactionId,
        "billAmount": billAmount,
        "code": code,
        "accountNumber": accountNumber,
        "billNumber": billNumber,
        "key1": key1,
        "key2": key2,
        "notificationNumber": notificationNumber,
        "hasCustomAmount": hasCustomAmount,
      };
}

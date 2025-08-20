class ArmyRecrtPayBillDataRequestModel {
  final String applicationCode;
  final String pin;
  final String trxRefNo;
  final bool? isCustomAmount;
  final double trxAmount;
  final double serviceCharge;
  final int applicantPostId;
  ArmyRecrtPayBillDataRequestModel({
    required this.applicationCode,
    required this.pin,
    required this.trxRefNo,
    this.isCustomAmount,
    required this.trxAmount,
    required this.serviceCharge,
    required this.applicantPostId,
  });

  factory ArmyRecrtPayBillDataRequestModel.fromJson(
          Map<String, dynamic> json) =>
      ArmyRecrtPayBillDataRequestModel(
        applicationCode: json["applicationCode"],
        pin: json["pin"],
        trxRefNo: json["trxRefNo"],
        isCustomAmount: json["isCustomAmount"],
        trxAmount: json["trxAmount"].toDouble(),
        serviceCharge: json["serviceCharge"].toDouble(),
        applicantPostId: json["applicantPostId"],
      );

  Map<String, dynamic> toJson() => {
        "applicationCode": applicationCode,
        "pin": pin,
        "trxRefNo": trxRefNo,
        "isCustomAmount": isCustomAmount,
        "trxAmount": trxAmount,
        "serviceCharge": serviceCharge,
        "applicantPostId": applicantPostId,
      };
}

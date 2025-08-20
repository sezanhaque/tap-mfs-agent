class ArmyRecrtGetBillDataResponseModel {
  final String? paymentStatus;
  final double? amountToPay;
  final String? fullName;
  final String? circularName;
  final String? postName;
  final String? fatherName;
  final String? applicationCode;
  final int? isCertificateValidate;
  final String? validationStatus;
  final int? applicantPostId;
  final String? message;

  ArmyRecrtGetBillDataResponseModel({
    this.paymentStatus,
    this.amountToPay,
    this.fullName,
    this.circularName,
    this.postName,
    this.fatherName,
    this.applicationCode,
    this.isCertificateValidate,
    this.validationStatus,
    this.applicantPostId,
    this.message,
  });

  factory ArmyRecrtGetBillDataResponseModel.fromJson(
          Map<String, dynamic> json) =>
      ArmyRecrtGetBillDataResponseModel(
        paymentStatus: json["paymentStatus"],
        amountToPay: json["amountToPay"],
        fullName: json["fullName"],
        circularName: json["circularName"],
        postName: json["postName"],
        fatherName: json["fatherName"],
        applicationCode: json["applicationCode"],
        isCertificateValidate: json["isCertificateValidate"],
        validationStatus: json["validationStatus"],
        applicantPostId: json["applicantPostId"],
        message: json["message"],
      );

  Map<String, dynamic> toJson() => {
        "paymentStatus": paymentStatus,
        "amountToPay": amountToPay,
        "fullName": fullName,
        "circularName": circularName,
        "postName": postName,
        "fatherName": fatherName,
        "applicationCode": applicationCode,
        "isCertificateValidate": isCertificateValidate,
        "validationStatus": validationStatus,
        "applicantPostId": applicantPostId,
        "message": message,
      };
}

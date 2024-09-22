class REBPostpaidReceiptModel {
  String? organizationName;
  String? smsAccountNumber;
  String? location;
  String? billno;
  String? billMonth;
  String? billYear;
  String? billAmount;
  String? serviceCharge;
  String? totalPaidAmount;
  String? paymentDate;
  String? tapAccountNumber;
  String? transactionId;
  String? paidAmount;
  String? logo;

  REBPostpaidReceiptModel({
    this.organizationName,
    this.smsAccountNumber,
    this.location,
    this.billno,
    this.billMonth,
    this.billYear,
    this.billAmount,
    this.serviceCharge,
    this.totalPaidAmount,
    this.paymentDate,
    this.tapAccountNumber,
    this.transactionId,
    this.paidAmount,
    this.logo,
  });

  REBPostpaidReceiptModel.fromJson(Map<String, dynamic> json) {
    organizationName = json['organizationName'];
    smsAccountNumber = json['smsAccountNumber'];
    location = json['location'];
    billno = json['billno'];
    billMonth = json['billMonth'];
    billYear = json['billYear'];
    billAmount = json['billAmount'];
    serviceCharge = json['serviceCharge'];
    totalPaidAmount = json['totalPaidAmount'];
    paymentDate = json['paymentDate'];
    tapAccountNumber = json['tapAccountNumber'];
    transactionId = json['transactionId'];
    paidAmount = json['paidAmount'];
    logo = json['logo'];
  }
}

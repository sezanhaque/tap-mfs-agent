class DPDCPostPaidReceiptModel {
  String organizationName;
  String customerNumber;
  String locationCode;
  String billNumber;
  String billMonthYear;
  String customerName;
  String billAmount;
  String serviceCharge;
  String totalPaidAmount;
  String paymentDate;
  String tapAccountNumber;
  String transactionId;

  DPDCPostPaidReceiptModel({
    this.organizationName,
    this.customerNumber,
    this.locationCode,
    this.billNumber,
    this.billMonthYear,
    this.customerName,
    this.billAmount,
    this.serviceCharge,
    this.totalPaidAmount,
    this.paymentDate,
    this.tapAccountNumber,
    this.transactionId,
  });

  DPDCPostPaidReceiptModel.fromJson(Map<String, dynamic> json) {
    organizationName = json['organizationName'];
    customerNumber = json['customerNumber'];
    locationCode = json['locationCode'];
    billNumber = json['billNumber'] ?? '';
    billMonthYear = json['billMonthYear'];
    customerName = json['customerName'];
    billAmount = json['billAmount'];
    serviceCharge = json['serviceCharge'];
    totalPaidAmount = json['totalPaidAmount'];
    paymentDate = json['paymentDate'];
    tapAccountNumber = json['tapAccountNumber'];
    transactionId = json['transactionId'];
  }
}

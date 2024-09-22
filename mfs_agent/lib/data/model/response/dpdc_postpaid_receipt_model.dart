class DPDCPostPaidReceiptModel {
  String? organizationName;
  String? customerNumber;
  String? locationCode;
  String? billNumber;
  String? billMonth;
  String? customerName;
  String? billAmount;
  String? serviceCharge;
  String? totalPaidAmount;
  String? paymentDate;
  String? tapAccount;
  String? transactionId;

  DPDCPostPaidReceiptModel({
    this.organizationName,
    this.customerNumber,
    this.locationCode,
    this.billNumber,
    this.billMonth,
    this.customerName,
    this.billAmount,
    this.serviceCharge,
    this.totalPaidAmount,
    this.paymentDate,
    this.tapAccount,
    this.transactionId,
  });

  DPDCPostPaidReceiptModel.fromJson(Map<String, dynamic> json) {
    organizationName = json['orgName'];
    customerNumber = json['customerNumber'];
    locationCode = json['locationCode'];
    billNumber = json['billNumber'] ?? '';
    billMonth = json['billMonth'];
    customerName = json['customerName'];
    billAmount = json['billAmount'];
    serviceCharge = json['serviceCharge'];
    totalPaidAmount = json['totalPaidAmount'];
    paymentDate = json['paymentDate'];
    tapAccount = json['tapAccount'];
    transactionId = json['transactionId'];
  }
}

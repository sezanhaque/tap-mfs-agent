class REBPrepaidReceiptModel {
  String organizationName;
  String meterNumber;
  String customerName;
  String billAmount;
  String paymentDate;
  String tapAccountNumber;
  String transactionId;
  String token;
  String sequenceNumber;

  REBPrepaidReceiptModel({
    this.organizationName,
    this.meterNumber,
    this.customerName,
    this.billAmount,
    this.paymentDate,
    this.tapAccountNumber,
    this.transactionId,
    this.token,
    this.sequenceNumber,
  });

  REBPrepaidReceiptModel.fromJson(Map<String, dynamic> json) {
    organizationName = json['organizationName'];
    meterNumber = json['meterNumber'];
    // customerName = json['customerName'] ? json['customerName'] : "";
    billAmount = json['billAmount'];
    paymentDate = json['paymentDate'];
    tapAccountNumber = json['tapAccountNumber'];
    transactionId = json['transactionId'];
    token = json['token'];
    sequenceNumber = json['sequenceNumber'];
  }
}

class DPDCPrePaidReceiptModel {
  String? organizationName;
  String? customerNo;
  String? meterNumber;
  String? customerName;
  String? totalBillAmount;
  String? energyCost;
  String? demandCharge;
  String? meterRent;
  String? rebate;
  String? vat;
  String? paidDebt;
  String? grossAmount;
  String? paidAmount;
  String? serviceCharge;
  String? paymentDate;
  String? tapAccountNumber;
  String? transactionId;
  String? token;
  String? sequenceNumber;

  DPDCPrePaidReceiptModel({
    this.organizationName,
    this.customerNo,
    this.meterNumber,
    this.customerName,
    this.totalBillAmount,
    this.energyCost,
    this.demandCharge,
    this.meterRent,
    this.rebate,
    this.vat,
    this.paidDebt,
    this.grossAmount,
    this.paidAmount,
    this.serviceCharge,
    this.paymentDate,
    this.tapAccountNumber,
    this.transactionId,
    this.token,
    this.sequenceNumber,
  });

  DPDCPrePaidReceiptModel.fromJson(Map<String, dynamic> json) {
    organizationName = json['organizationName'] ?? "N/A";
    customerNo = json['customerNo'] ?? "N/A";
    meterNumber = json['meterNumber'] ?? "N/A";
    customerName = json['customerName'] ?? "N/A";
    totalBillAmount = json['billAmount'] ?? "N/A";
    energyCost = json['energyCost'] ?? "N/A";
    demandCharge = json['demandCharge'] ?? "N/A";
    meterRent = json['meterRent'] ?? "N/A";
    rebate = json['rebate'] ?? "N/A";
    vat = json['vat'] ?? "N/A";
    paidDebt = json['paidDebt'] ?? "N/A";
    grossAmount = json['grossAmount'] ?? "N/A";
    paidAmount = json['totalPaidAmount'] ?? "N/A";
    serviceCharge = json['serviceCharge'] ?? "N/A";
    paymentDate = json['paymentDate'] ?? "N/A";
    tapAccountNumber = json['tapAccountNumber'] ?? "N/A";
    transactionId = json['transactionId'] ?? "N/A";
    token = json['token'] ?? "N/A";
    sequenceNumber = json['sequenceNumber'] ?? "N/A";
  }
}

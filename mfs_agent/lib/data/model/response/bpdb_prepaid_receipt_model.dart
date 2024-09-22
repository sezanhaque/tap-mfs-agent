class BPDBPRReceiptModel {
  String? organizationName;
  String? meterNumber;
  String? rechargeAmount;
  String? customerName;
  String? vendingAmount;
  String? energyCost;
  String? totalCharge;
  String? demandCharge;
  String? meterRent;
  String? vat;
  String? rebate;
  String? billAmount;
  String? serviceCharge;
  String? totalPaidAmount;
  String? paymentDate;
  String? tapAccountNumber;
  String? transactionId;
  String? token;
  String? sequenceNumber;
  String? logo;

  BPDBPRReceiptModel(
      {this.organizationName,
      this.meterNumber,
      this.rechargeAmount,
      this.customerName,
      this.vendingAmount,
      this.energyCost,
      this.totalCharge,
      this.demandCharge,
      this.meterRent,
      this.vat,
      this.rebate,
      this.billAmount,
      this.serviceCharge,
      this.totalPaidAmount,
      this.paymentDate,
      this.tapAccountNumber,
      this.transactionId,
      this.token,
      this.sequenceNumber,
      this.logo});

  BPDBPRReceiptModel.fromJson(Map<String, dynamic> json) {
    organizationName = json['organizationName'] ?? "N/A";
    meterNumber = json['meterNumber'] ?? "N/A";
    rechargeAmount = json['billAmount'] ?? "N/A";
    customerName = json['customerName'] ?? "N/A";
    vendingAmount = json['vendingAmount'] ?? "N/A";
    energyCost = json['energyCost'] ?? "N/A";
    totalCharge = json['totalCharge'] ?? "N/A";
    demandCharge = json['demandCharge'] ?? "N/A";
    meterRent = json['meterRent'] ?? "N/A";
    vat = json['vat'] ?? "N/A";
    rebate = json['rebate'] ?? "N/A";
    billAmount = json['billAmount'] ?? "N/A";
    serviceCharge = json['serviceCharge'] ?? "N/A";
    totalPaidAmount = json['paidAmount'] ?? "N/A";
    paymentDate = json['paymentDate'] ?? "N/A";
    tapAccountNumber = json['tapAccountNumber'] ?? "N/A";
    transactionId = json['transactionId'] ?? "N/A";
    token = json['token'] ?? "N/A";
    sequenceNumber = json['sequenceNumber'] ?? "N/A";
    logo = json['logo'] ?? "N/A";
  }
}

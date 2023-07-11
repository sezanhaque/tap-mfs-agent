class BPDBPRReceiptModel {
  String organizationName;
  String meterNumber;
  String rechargeAmount;
  String customerName;
  String vendingAmount;
  String energyCost;
  String totalCharge;
  String demandCharge;
  String meterRent;
  String vat;
  String rebate;
  String billAmount;
  String serviceCharge;
  String totalPaidAmount;
  String paymentDate;
  String tapAccountNumber;
  String transactionId;
  String token;
  String sequenceNumber;
  String logo;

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
    organizationName = json['organizationName'];
    meterNumber = json['meterNumber'];
    rechargeAmount = json['billAmount'];
    customerName = json['customerName'];
    vendingAmount = json['vendingAmount'];
    energyCost = json['energyCost'];
    totalCharge = json['totalCharge'];
    demandCharge = json['demandCharge'];
    meterRent = json['meterRent'];
    vat = json['vat'];
    rebate = json['rebate'];
    billAmount = json['billAmount'];
    serviceCharge = json['serviceCharge'];
    totalPaidAmount = json['paidAmount'];
    paymentDate = json['paymentDate'];
    tapAccountNumber = json['tapAccountNumber'];
    transactionId = json['transactionId'];
    token = json['token'];
    sequenceNumber = json['sequenceNumber'];
    logo = json['logo'];
  }
}

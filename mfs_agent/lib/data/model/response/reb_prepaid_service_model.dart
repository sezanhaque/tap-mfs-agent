class REBPrepaidServiceModel {
  String? transactionId;
  String? transactionDate;
  String? meterNumber;
  String? amount;

  REBPrepaidServiceModel(
      {this.transactionDate,
      this.transactionId,
      this.meterNumber,
      this.amount});

  REBPrepaidServiceModel.fromJson(Map<String, dynamic> json) {
    transactionId = json['transactionId'];
    transactionDate = json['transactionDate'];
    meterNumber = json['meterNumber'];
    amount = json['amount'];
  }
}

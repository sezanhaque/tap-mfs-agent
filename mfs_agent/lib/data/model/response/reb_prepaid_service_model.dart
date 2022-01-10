class REBPrepaidServiceModel {
  String meterNumber;
  String notificationNumber;
  String transactionId;
  double billAmount;

  REBPrepaidServiceModel(
      {this.meterNumber,
      this.notificationNumber,
      this.transactionId,
      this.billAmount});

  REBPrepaidServiceModel.fromJson(Map<String, dynamic> json) {
    meterNumber = json['meterNumber'];
    notificationNumber = json['notificationNumber'];
    transactionId = json['transactionId'];
    billAmount = json['billAmount'];
  }
}

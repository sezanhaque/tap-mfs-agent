class StatementModel {
  String? transactionType;
  double? amount;
  String? transactionDate;
  String? txCode;
  int? senderNumber;
  int? receiverNumber;
  String? senderName;
  String? receiverName;
  String? actionType;

  StatementModel(
      {this.transactionType,
      this.amount,
      this.transactionDate,
      this.txCode,
      this.senderNumber,
      this.receiverNumber,
      this.senderName,
      this.receiverName,
      this.actionType});
  StatementModel.fromJson(Map<String, dynamic> json) {
    transactionType = json['transactionType'];
    amount = json['amount'];
    transactionDate = json['transactionDate'];
    txCode = json['txCode'];
    senderNumber = json['senderNumber'];
    receiverNumber = json['receiverNumber'];
    senderName = json['senderName'];
    receiverName = json['receiverName'];
    actionType = json['actionType'];
  }
}

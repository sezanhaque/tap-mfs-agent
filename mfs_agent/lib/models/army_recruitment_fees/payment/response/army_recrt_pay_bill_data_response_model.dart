class ArmyRecrtPayBillDataResponseModel {
  final String? txCode;
  final String? message;
  final String? fromAccount;
  final double? amount;
  final String? transactionDateTime;
  final double? chargeAmount;

  ArmyRecrtPayBillDataResponseModel({
    this.txCode,
    this.message,
    this.fromAccount,
    this.amount,
    this.transactionDateTime,
    this.chargeAmount,
  });

  factory ArmyRecrtPayBillDataResponseModel.fromJson(
          Map<String, dynamic> json) =>
      ArmyRecrtPayBillDataResponseModel(
        txCode: json["TxCode"],
        message: json["Message"],
        fromAccount: json["FromAccount"],
        amount: json["Amount"].toDouble(),
        transactionDateTime: json["TransactionDateTime"],
        chargeAmount: json["ChargeAmount"].toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "TxCode": txCode,
        "Message": message,
        "FromAccount": fromAccount,
        "Amount": amount,
        "TransactionDateTime": transactionDateTime,
        "ChargeAmount": chargeAmount,
      };
}

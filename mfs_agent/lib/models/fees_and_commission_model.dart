class FeesAndCommissionModel {
  double transactionFee;
  String transactionType;
  String typeCode;
  double commission;
  double amount;
  double totalAmount;
  FeesAndCommissionModel();
  double _parseValue(value) {
    if (value == null)
      return 0;
    else
      return value.toDouble();
  }

  FeesAndCommissionModel.fromJson(Map<String, dynamic> json) {
    transactionFee = _parseValue(json['transactionFee']);
    transactionType = json['transactionType'];
    typeCode = json['typeCode'];
    commission = double.parse(json['commission']);
    amount = _parseValue(json['amount']);
    totalAmount = transactionFee + amount;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['transactionFee'] = this.transactionFee;
    data['transactionType'] = this.transactionType;
    data['typeCode'] = this.typeCode;
    data['commission'] = this.commission;
    data['amount'] = this.amount;
    return data;
  }
}

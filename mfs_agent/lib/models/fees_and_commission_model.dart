class FeesAndCommissionModel {
  double? transactionFee;
  String? transactionType;
  String? typeCode;
  double? commission;
  double? amount;
  late double totalAmount;
  FeesAndCommissionModel();
  double? _parseValue(String? value) {
    if (value == null || value.isEmpty) {
      return 0;
    } else {
      return double.tryParse(value);
    }
  }

  FeesAndCommissionModel.fromJson(Map<String, dynamic> json) {
    transactionFee = _parseValue(json['transactionFee']);
    transactionType = json['transactionType'];
    typeCode = json['typeCode'];
    commission = json['commission'];
    amount = _parseValue(json['amount']);
    totalAmount = transactionFee! + amount! - commission!;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['transactionFee'] = transactionFee;
    data['transactionType'] = transactionType;
    data['typeCode'] = typeCode;
    data['commission'] = commission;
    data['amount'] = amount;
    return data;
  }
}

class FeesAndCommissionModel {
  double? transactionFee;
  String? transactionType;
  String? typeCode;
  double? commission;
  double? amount;
  late double totalAmount;

  FeesAndCommissionModel();

  double _parseValue(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String && value.isNotEmpty) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  FeesAndCommissionModel.fromJson(Map<String, dynamic> json) {
    transactionFee = _parseValue(json['transactionFee']);
    transactionType = json['transactionType'];
    typeCode = json['typeCode'];
    commission = _parseValue(json['commission']);
    amount = _parseValue(json['amount']);
    totalAmount = transactionFee! + amount! - commission!;
  }

  Map<String, dynamic> toJson() {
    return {
      'transactionFee': transactionFee,
      'transactionType': transactionType,
      'typeCode': typeCode,
      'commission': commission,
      'amount': amount,
    };
  }
}

class FeesAndChargesModel {
  double? Amount;
  int? ChannelId;
  int? FromUserNumber;
  int? ToUserNumber;
  String? TransactionType;
  double? ChargeAmount;
  double? CommissionAmount;
  bool? HasSufficientBalance;
  double? NewBalance;
  double? OldBalance;
  double? TotalPayable;
  FeesAndChargesModel({
    this.Amount,
    this.ChannelId,
    this.FromUserNumber,
    this.ToUserNumber,
  });
  double? _parseValue(dynamic value) {
    if (value == null) {
      return 0;
    } else if (value is String) {
      if (value.isEmpty) return 0;
      return double.tryParse(value);
    } else if (value is num) {
      return value.toDouble();
    } else {
      return 0;
    }
  }

  FeesAndChargesModel.fromJson(Map<String, dynamic> json) {
    Amount = _parseValue(json['Amount']);
    ChannelId = json['ChannelId'];
    FromUserNumber = json['FromUserNumber'];
    ToUserNumber = json['ToUserNumber'];
    TransactionType = json['TransactionType'];
    ChargeAmount = _parseValue(json['ChargeAmount']);
    CommissionAmount = _parseValue(json['CommissionAmount']);
    HasSufficientBalance = json['HasSufficientBalance'];
    NewBalance = _parseValue(json['NewBalance']);
    OldBalance = _parseValue(json['OldBalance']);
    TotalPayable = _parseValue(json['TotalPayable']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['Amount'] = Amount;
    data['ChannelId'] = ChannelId;
    data['FromUserNumber'] = FromUserNumber;
    data['ToUserNumber'] = ToUserNumber;
    data['TransactionType'] = TransactionType;
    data['ChargeAmount'] = ChargeAmount;
    data['CommissionAmount'] = CommissionAmount;
    data['HasSufficientBalance'] = HasSufficientBalance;
    data['NewBalance'] = NewBalance;
    data['OldBalance'] = OldBalance;
    data['TotalPayable'] = TotalPayable;
    return data;
  }
}

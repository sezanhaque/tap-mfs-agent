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
  FeesAndChargesModel(
      {this.Amount, this.ChannelId, this.FromUserNumber, this.ToUserNumber});
  double? _parseValue(value) {
    if (value == null)
      return 0;
    else
      return value.toDouble();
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
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['Amount'] = this.Amount;
    data['ChannelId'] = this.ChannelId;
    data['FromUserNumber'] = this.FromUserNumber;
    data['ToUserNumber'] = this.ToUserNumber;
    data['TransactionType'] = this.TransactionType;
    data['ChargeAmount'] = this.ChargeAmount;
    data['CommissionAmount'] = this.CommissionAmount;
    data['HasSufficientBalance'] = this.HasSufficientBalance;
    data['NewBalance'] = this.NewBalance;
    data['OldBalance'] = this.OldBalance;
    data['TotalPayable'] = this.TotalPayable;
    return data;
  }
}

class FeesAndChargesModel {
  int Amount;
  int ChannelId;
  int FromUserNumber;
  int ToUserNumber;
  String TransactionType;
  double ChargeAmount;
  double CommissionAmount;
  bool HasSufficientBalance;
  double NewBalance;
  double OldBalance;
  double TotalPayable;
  FeesAndChargesModel(
      {this.Amount, this.ChannelId, this.FromUserNumber, this.ToUserNumber});

  FeesAndChargesModel.fromJson(Map<String, dynamic> json) {
    Amount = json['Amount'];
    ChannelId = json['ChannelId'];
    FromUserNumber = json['FromUserNumber'];
    ToUserNumber = json['ToUserNumber'];
    TransactionType = json['TransactionType'];
    ChargeAmount = json['ChargeAmount'];
    CommissionAmount = json['CommissionAmount'];
    HasSufficientBalance = json['HasSufficientBalance'];
    NewBalance = json['NewBalance'];
    OldBalance = json['OldBalance'];
    TotalPayable = json['TotalPayable'];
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

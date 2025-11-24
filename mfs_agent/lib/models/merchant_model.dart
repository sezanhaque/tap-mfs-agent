class MerchantModel {
  int? id;
  int? accountNumber;
  String? accountType;
  String? accountName;
  MerchantModel({
    this.id,
    this.accountNumber,
    this.accountType,
    this.accountName,
  });

  MerchantModel.fromJson(Map<String, dynamic> json) {
    id = json['accountId'];
    accountNumber = json['accountNumber'];
    accountType = json['accountType'];
    accountName = json['accountName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['accountId'] = id;
    data['accountNumber'] = accountNumber;
    data['accountType'] = accountType;
    data['accountName'] = accountName;
    return data;
  }
}

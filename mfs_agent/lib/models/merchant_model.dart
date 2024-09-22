class MerchantModel {
  int? id;
  int? accountNumber;
  String? accountType;
  String? accountName;
  MerchantModel({this.id, this.accountNumber, this.accountType, this.accountName});

  MerchantModel.fromJson(Map<String, dynamic> json) {
    id = json['accountId'];
    accountNumber = json['accountNumber'];
    accountType = json['accountType'];
    accountName = json['accountName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['accountId'] = this.id;
    data['accountNumber'] = this.accountNumber;
    data['accountType'] = this.accountType;
    data['accountName'] = this.accountName;
    return data;
  }
}

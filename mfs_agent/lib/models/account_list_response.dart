class AccountListResponse {
  String? accountName;
  String? accountNumber;
  String? bankCode;
  String? bankName;
  bool? isSave;

  AccountListResponse({
    this.accountName,
    this.accountNumber,
    this.bankCode,
    this.bankName,
    this.isSave,
  });

  AccountListResponse.fromJson(Map<String, dynamic> json) {
    accountName = json['accountName'];
    accountNumber = json['accountNumber'];
    bankCode = json['bankCode'];
    bankName = json['bankName'];
    isSave = json['isSave'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['accountName'] = accountName;
    data['accountNumber'] = accountNumber;
    data['bankCode'] = bankCode;
    data['bankName'] = bankName;
    data['isSave'] = isSave;
    return data;
  }
}

class AccountListRequest {
  String? bankCode;
  int? linkedAccountListType;

  AccountListRequest({this.bankCode, this.linkedAccountListType});

  AccountListRequest.fromJson(Map<String, dynamic> json) {
    bankCode = json['bankCode'];
    linkedAccountListType = json['linkedAccountListType'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['bankCode'] = bankCode;
    data['linkedAccountListType'] = linkedAccountListType;
    return data;
  }
}

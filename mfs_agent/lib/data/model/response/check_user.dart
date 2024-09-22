class CheckUser {
  bool? doesUserExist;
  bool? isDeviceLocked;
  bool? isAccountLocked;
  int? accountTypeKey;
  String? accountTypeName;
  int? statusCode;
  String? message;

  CheckUser(
      {this.doesUserExist,
      this.isDeviceLocked,
      this.isAccountLocked,
      this.accountTypeKey,
      this.accountTypeName,
      this.statusCode,
      this.message});

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['doesUserExist'] = this.doesUserExist;
    data['isDeviceLocked'] = this.isDeviceLocked;
    data['isAccountLocked'] = this.isAccountLocked;
    data['accountTypeKey'] = this.accountTypeKey;
    data['accountTypeName'] = this.accountTypeName;
    data['statusCode'] = this.statusCode;
    data['message'] = this.message;
    return data;
  }

  CheckUser.fromJson(Map<String, dynamic> json) {
    doesUserExist = json['doesUserExist'];
    isDeviceLocked = json['isDeviceLocked'];
    isAccountLocked = json['isAccountLocked'];
    accountTypeKey = json['accountTypeKey'];
    accountTypeName = json['accountTypeName'];
    statusCode = json['statusCode'];
    message = json['message'];
  }
}

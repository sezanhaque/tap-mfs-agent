class DPDCPostPaidBody {
  String? billMonth;
  String? locationCode;
  String? accountNumber;
  String? pin;

  DPDCPostPaidBody(
      {this.billMonth, this.locationCode, this.accountNumber, this.pin});

  DPDCPostPaidBody.fromJson(Map<String, dynamic> json) {
    billMonth = json['billMonth'];
    locationCode = json['locationCode'];
    accountNumber = json['accountNumber'];
    pin = json['pin'];
  }
}

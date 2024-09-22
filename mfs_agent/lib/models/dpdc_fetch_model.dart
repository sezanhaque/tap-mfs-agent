class DPDCFetchModal {
  double? billAmount;
  String? transactionId;
  String? lastPayDate;
  double? vat;
  String? locationCode;
  String? accountNumber;
  String? billNo;
  double? dpdcAmount;
  String? customerName;
  String? customerNo;
  String? tariffProgram;
  String? meterNo;
  String? meterType;
  DPDCFetchModal();

  double? _parseValue(value) {
    if (value == null)
      return 0;
    else
      return value.toDouble();
  }

  double _stringToDouble(value) {
    if (value == null)
      return 0;
    else
      return double.parse(value);
  }

  DPDCFetchModal.fromJson(Map<String, dynamic> json) {
    billAmount = _stringToDouble(json['billAmount']);
    transactionId = json['transactionId'];
    lastPayDate = json['lastPayDate'];
    vat = _stringToDouble(json['vat']);
    locationCode = json['locationCode'];
    accountNumber = json['accountNumber'];
    billNo = json['billNo'];
    dpdcAmount = _stringToDouble(json['dpdcAmount']);
    customerName = json['customerName'];
    customerNo = json['customerNo'];
    tariffProgram = json['tariffProgram'];
    meterNo = json['meterNo'];
    meterType = json['meterType'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['billAmount'] = this.billAmount;
    data['transactionId'] = this.transactionId;
    data['lastPayDate'] = this.lastPayDate;
    data['vat'] = this.vat;
    data['locationCode'] = this.locationCode;
    data['accountNumber'] = this.accountNumber;
    data['billNo'] = this.billNo;
    data['dpdcAmount'] = this.dpdcAmount;
    data['customerName'] = this.customerName;
    data['customerNo'] = this.customerNo;
    data['tariffProgram'] = this.tariffProgram;
    data['meterNo'] = this.meterNo;
    data['meterType'] = this.meterType;
    return data;
  }
}

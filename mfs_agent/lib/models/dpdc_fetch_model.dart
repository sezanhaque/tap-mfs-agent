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

  double _stringToDouble(String? value) {
    if (value == null || value.isEmpty) {
      return 0;
    } else {
      return double.parse(value);
    }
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
    final Map<String, dynamic> data = <String, dynamic>{};
    data['billAmount'] = billAmount;
    data['transactionId'] = transactionId;
    data['lastPayDate'] = lastPayDate;
    data['vat'] = vat;
    data['locationCode'] = locationCode;
    data['accountNumber'] = accountNumber;
    data['billNo'] = billNo;
    data['dpdcAmount'] = dpdcAmount;
    data['customerName'] = customerName;
    data['customerNo'] = customerNo;
    data['tariffProgram'] = tariffProgram;
    data['meterNo'] = meterNo;
    data['meterType'] = meterType;
    return data;
  }
}

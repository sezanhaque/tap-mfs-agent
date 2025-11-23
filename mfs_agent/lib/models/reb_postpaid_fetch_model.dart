class REBPOSTPAIDFETCHMODAL {
  String? responseType;
  String? responseMessage;
  String? transactionId;
  String? responseCode;

  String? billAmount;
  Map? tableData;
  Map<String, dynamic>? payload;
  String? date;
  String? billMonth;
  String? billYear;
  String? accountNumber;
  String? notificationNumber;
  String? billerCode;

  REBPOSTPAIDFETCHMODAL();

  REBPOSTPAIDFETCHMODAL.fromJson(Map<String, dynamic> json) {
    responseType = json['response']['responseType'];
    responseMessage = json['response']['responseMessage'];
    transactionId = json['response']['transactionId'];
    responseCode = json['response']['responseCode'];

    // tableData = json['tableData'];
    if (responseType == "success") {
      transactionId = json['response']['transactionId'];
      payload = json['payload'];
      billAmount = json['billAmount'];
      billMonth = json['payload']['key1'];
      billYear = json['payload']['key5'];
      date = json['payload']['key6'];
      accountNumber = json['payload']['accountNumber'];
      notificationNumber = json['payload']['notificationNumber'];
      billerCode = json['payload']['billerCode'];
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();

    data['response']['responseType'] = this.responseType;
    data['response']['responseMessage'] = this.responseMessage;
    data['response']['transactionId'] = this.transactionId;
    data['response']['responseCode'] = this.responseCode;

    data['billAmount'] = this.billAmount;
    // data['tableData'] = this.tableData;
    data['payload'] = this.payload;
    data['payload']['date'] = this.date;
    data['payload']['transactionId'] = this.transactionId;
    data['payload']['accountNumber'] = this.accountNumber;
    data['payload']['notificationNumber'] = this.notificationNumber;
    data['payload']['billerCode'] = this.billerCode;

    return data;
  }
}

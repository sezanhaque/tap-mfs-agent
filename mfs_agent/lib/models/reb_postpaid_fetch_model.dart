class RebPostpaidFetchModel {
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

  RebPostpaidFetchModel();

  RebPostpaidFetchModel.fromJson(Map<String, dynamic> json) {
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
    final Map<String, dynamic> data = <String, dynamic>{};

    data['response']['responseType'] = responseType;
    data['response']['responseMessage'] = responseMessage;
    data['response']['transactionId'] = transactionId;
    data['response']['responseCode'] = responseCode;

    data['billAmount'] = billAmount;
    // data['tableData'] = this.tableData;
    data['payload'] = payload;
    data['payload']['date'] = date;
    data['payload']['transactionId'] = transactionId;
    data['payload']['accountNumber'] = accountNumber;
    data['payload']['notificationNumber'] = notificationNumber;
    data['payload']['billerCode'] = billerCode;

    return data;
  }
}

class BPDBPRFetchModel {
  String? responseType;
  String? responseMessage;
  String? transactionId;
  String? responseCode;

  String? billAmount;
  String? customerName;
  String? tableData;
  String? payload;

  BPDBPRFetchModel();

  BPDBPRFetchModel.fromJson(Map<String, dynamic> json) {
    responseType = json['response']['responseType'];
    responseMessage = json['response']['responseMessage'];
    transactionId = json['response']['transactionId'];
    responseCode = json['response']['responseCode'];

    billAmount = json['billAmount'];
    customerName = json['customerName'];
    tableData = json['tableData'];
    payload = json['payload'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};

    data['response']['responseType'] = responseType;
    data['response']['responseMessage'] = responseMessage;
    data['response']['transactionId'] = transactionId;
    data['response']['responseCode'] = responseCode;

    data['billAmount'] = billAmount;
    data['customerName'] = customerName;
    data['tableData'] = tableData;
    data['payload'] = payload;

    return data;
  }
}

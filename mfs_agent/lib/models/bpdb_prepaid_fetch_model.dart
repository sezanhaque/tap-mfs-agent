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
    final Map<String, dynamic> data = new Map<String, dynamic>();

    data['response']['responseType'] = this.responseType;
    data['response']['responseMessage'] = this.responseMessage;
    data['response']['transactionId'] = this.transactionId;
    data['response']['responseCode'] = this.responseCode;

    data['billAmount'] = this.billAmount;
    data['customerName'] = this.customerName;
    data['tableData'] = this.tableData;
    data['payload'] = this.payload;

    return data;
  }
}

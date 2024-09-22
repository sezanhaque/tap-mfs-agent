class ReceiptConfigDataModel {
  String? code;

  ReceiptConfigDataModel({this.code});

  ReceiptConfigDataModel.fromJson(Map<String, dynamic> json) {
    code = json['code'];
  }
}

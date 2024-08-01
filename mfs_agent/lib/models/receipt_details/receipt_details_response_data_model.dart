import 'package:agentapp/models/receipt_details/billing_data_model.dart';

class ReceiptDetailsResponseDataModel {
  // String responseCode;
  // String responseType;
  // String responseMessage;
  // List<BillingDataModel> billingData;
  // String logo;

  final String responseCode;
  final String responseType;
  final String responseMessage;
  final List<BillingDataModel> billingData;
  final String logo;

  ReceiptDetailsResponseDataModel(
      {this.responseCode,
      this.responseType,
      this.responseMessage,
      this.billingData,
      this.logo});

  // ReceiptDetailsResponseDataModel.fromJson(Map<String, dynamic> json) {
  //   responseCode = json['responseCode'] ?? "";
  //   responseType = json['responseType'] ?? "";
  //   responseMessage = json['responseMessage'] ?? "";
  //   billingData = json['billingData'] == null
  //       ? []
  //       : List<BillingDataModel>.from(
  //           json['billingData'].map((BillingDataModel x) => x.toJson())).toList();
  //   logo = json['logo'] ?? "";
  // }

  factory ReceiptDetailsResponseDataModel.fromJson(Map<String, dynamic> json) {
    var list = json['billingData'] as List;
    List<BillingDataModel> billingDataList =
        list.map((i) => BillingDataModel.fromJson(i)).toList();

    return ReceiptDetailsResponseDataModel(
      responseCode: json['responseCode'],
      responseType: json['responseType'],
      responseMessage: json['responseMessage'],
      billingData: billingDataList,
      logo: json['logo'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['responseCode'] = this.responseCode;
    data['responseType'] = this.responseType;
    data['responseMessage'] = this.responseMessage;
    if (this.billingData != null) {
      data['billingData'] = this.billingData.map((v) => v.toJson()).toList();
    }
    data['logo'] = this.logo;
    return data;
  }
}

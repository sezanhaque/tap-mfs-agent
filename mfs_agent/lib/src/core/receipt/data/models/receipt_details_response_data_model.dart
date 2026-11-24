import 'package:agentapp/src/core/receipt/data/models/billing_data_model.dart';

class ReceiptDetailsResponseDataModel {
  final String? responseCode;
  final String? responseType;
  final String? responseMessage;
  final List<BillingDataModel>? billingData;
  final String? logo;

  ReceiptDetailsResponseDataModel({
    required this.responseCode,
    required this.responseType,
    required this.responseMessage,
    required this.billingData,
    required this.logo,
  });

  factory ReceiptDetailsResponseDataModel.fromJson(Map<String, dynamic> json) {
    if (json['billingData'] == null) {
      return ReceiptDetailsResponseDataModel(
        responseCode: json['responseCode'],
        responseType: json['responseType'],
        responseMessage: json['responseMessage'],
        billingData: [],
        logo: json['logo'] ?? "",
      );
    }

    var list = json['billingData'] as List;
    List<BillingDataModel> billingDataList = list
        .map((i) => BillingDataModel.fromJson(i))
        .toList();

    return ReceiptDetailsResponseDataModel(
      responseCode: json['responseCode'],
      responseType: json['responseType'],
      responseMessage: json['responseMessage'],
      billingData: billingDataList,
      logo: json['logo'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['responseCode'] = responseCode;
    data['responseType'] = responseType;
    data['responseMessage'] = responseMessage;
    data['billingData'] = billingData?.map((v) => v.toJson()).toList();
    data['logo'] = logo;
    return data;
  }
}

import 'package:agentapp/models/dynamic_response_payload.dart';

class InstitutePreviewPaymentModel {
  InstitutePreviewPaymentModel({
    this.response,
    this.billAmount,
    this.payload,
  });

  final PreviewResponse response;
  final String billAmount;
  final List<Payload> payload;
  bool isCustomAmount = false;
  String chargeAmount = "";
  double totalAmount;

  factory InstitutePreviewPaymentModel.fromJson(Map<String, dynamic> json) {
    return InstitutePreviewPaymentModel(
      response: json["response"] == null
          ? null
          : PreviewResponse.fromJson(json["response"]),
      billAmount: json["billAmount"].toString(),
      payload: json["payload"] == null
          ? []
          : List<Payload>.from(json["payload"].map((x) => Payload.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "response": response?.toJson(),
        "billAmount": billAmount,
        // "payload": payload.map((x) => x?.toJson()).toList(),
        "payload": payload.map((Payload element) {
          if (element.key != "hasCustomAmount") {
            return element.toJson();
          } else {
            if (element.value == "true") {
              this.isCustomAmount = true;
            }
          }
        }).toList(),
      };
}

class PreviewResponse {
  PreviewResponse({
    this.responseCode,
    this.responseType,
    this.responseMessage,
    this.transactionId,
  });

  final String responseCode;
  final String responseType;
  final dynamic responseMessage;
  final String transactionId;

  factory PreviewResponse.fromJson(Map<String, dynamic> json) {
    return PreviewResponse(
      responseCode: json["responseCode"] ?? "",
      responseType: json["responseType"] ?? "",
      responseMessage: json["responseMessage"],
      transactionId: json["transactionId"] ?? "",
    );
  }

  Map<String, dynamic> toJson() => {
        "responseCode": responseCode,
        "responseType": responseType,
        "responseMessage": responseMessage,
        "transactionId": transactionId,
      };
}

import 'package:agentapp/models/dynamic_response_payload.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

class InstitutePreviewPaymentModel {
  InstitutePreviewPaymentModel({
    required this.response,
    required this.billAmount,
    required this.payload,
  });

  PreviewResponse? response;
  String? billAmount;
  List<Payload>? payload;
  String? chargeAmount;
  double? totalAmount;
  bool isCustomAmount = false;

  InstitutePreviewPaymentModel.fromJson(Map<String, dynamic> json) {
    response = json["response"] == null
        ? null
        : PreviewResponse.fromJson(json["response"]);
    billAmount = json["billAmount"].toString();
    payload = json["payload"] == null
        ? []
        : List<Payload>.from(
            json["payload"].map((x) {
              Payload payload = Payload.fromJson(x);
              if (payload.key == "hasCustomAmount" && payload.value == "true") {
                isCustomAmount = true;
              }
              return payload;
            }),
          );
  }

  Map<String, dynamic> toJson() => {
    "response": response?.toJson(),
    "billAmount": billAmount,
    "payload": payload?.map((x) => x.toJson()).toList(),
  };

  /// Function to get Response message.
  String getResponseMessage() {
    return response?.responseMessage ?? 'something_went_wrong'.tr;
  }
}

class PreviewResponse {
  PreviewResponse({
    required this.responseCode,
    required this.responseType,
    required this.responseMessage,
    required this.transactionId,
  });

  final String? responseCode;
  final String? responseType;
  final String? responseMessage;
  final String? transactionId;

  factory PreviewResponse.fromJson(Map<String, dynamic> json) {
    return PreviewResponse(
      responseCode: json["responseCode"] ?? "",
      responseType: json["responseType"] ?? "",
      responseMessage: json["responseMessage"] ?? "",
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

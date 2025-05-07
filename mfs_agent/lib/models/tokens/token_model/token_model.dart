import 'package:agentapp/models/tokens/token_model/token_data_model.dart';

class TokenModel {
  final TokenDataModel? data;
  final String? responseMessage;
  final String? responseCode;

  TokenModel({
    this.data,
    this.responseMessage,
    this.responseCode,
  });

  factory TokenModel.fromJson(Map<String, dynamic> json) => TokenModel(
        data:
            json["data"] == null ? null : TokenDataModel.fromJson(json["data"]),
        responseMessage: json["responseMessage"],
        responseCode: json["responseCode"],
      );

  Map<String, dynamic> toJson() => {
        "data": data?.toJson(),
        "responseMessage": responseMessage,
        "responseCode": responseCode,
      };

  TokenModel copyWith({
    TokenDataModel? data,
    String? responseMessage,
    String? responseCode,
  }) =>
      TokenModel(
        data: data ?? this.data,
        responseMessage: responseMessage ?? this.responseMessage,
        responseCode: responseCode ?? this.responseCode,
      );
}

import 'dart:convert';

import 'package:agentapp/models/utility_bill/ub_dynamic_field_model.dart';

class UbPayloadModel {
  UbPayloadModel({
    required this.statusCode,
    required this.message,
    required this.trxRefNo,
    required this.data,
  });

  final String statusCode;
  final String message;
  final dynamic trxRefNo;
  final List<UbPayloadData> data;

  factory UbPayloadModel.fromJson(Map<String, dynamic> json) {
    return UbPayloadModel(
      statusCode: json["statusCode"] ?? "000",
      message: json["message"] ?? "",
      trxRefNo: json["trxRefNo"],
      data: json["data"] == null
          ? []
          : List<UbPayloadData>.from(
              json["data"]!.map((x) => UbPayloadData.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "message": message,
        "trxRefNo": trxRefNo,
        "data": data.map((x) => x.toJson()).toList(),
      };
}

class UbPayloadData {
  UbPayloadData({
    required this.billerCode,
    required this.billerName,
    required this.utilityType,
    required this.payload,
    required this.seq,
    required this.logo,
    required this.customAmt,
  });

  final String billerCode;
  final String billerName;
  final String utilityType;
  final List<UbDynamicFieldModel> payload;
  final int seq;
  final String logo;
  final bool customAmt;

  factory UbPayloadData.fromJson(Map<String, dynamic> json) {
    return UbPayloadData(
      billerCode: json["billerCode"] ?? "",
      billerName: json["billerName"] ?? "",
      utilityType: json["utilityType"] ?? "",
      payload: json["payload"] == null
          ? []
          : List<UbDynamicFieldModel>.from(jsonDecode(json["payload"])
              .map((x) => UbDynamicFieldModel.fromJson(x))),
      seq: json["seq"] ?? 0,
      logo: json["logo"] ?? "",
      customAmt: json["customAmt"],
    );
  }

  Map<String, dynamic> toJson() => {
        "billerCode": billerCode,
        "billerName": billerName,
        "utilityType": utilityType,
        "payload": jsonEncode(payload),
        "seq": seq,
        "logo": logo,
        "customAmt": customAmt,
      };
}

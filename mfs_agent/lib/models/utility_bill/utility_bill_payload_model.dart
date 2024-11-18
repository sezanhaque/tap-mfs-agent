import 'dart:convert';

import 'package:agentapp/models/utility_bill/utility_bill_dynamic_field_model.dart';

class UtilityBillPayloadModel {
  UtilityBillPayloadModel({
    required this.statusCode,
    required this.message,
    required this.trxRefNo,
    required this.data,
  });

  final String statusCode;
  final String message;
  final dynamic trxRefNo;
  final List<UtilityPayloadData> data;

  factory UtilityBillPayloadModel.fromJson(Map<String, dynamic> json) {
    return UtilityBillPayloadModel(
      statusCode: json["statusCode"] ?? "000",
      message: json["message"] ?? "",
      trxRefNo: json["trxRefNo"],
      data: json["data"] == null
          ? []
          : List<UtilityPayloadData>.from(
              json["data"]!.map((x) => UtilityPayloadData.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "message": message,
        "trxRefNo": trxRefNo,
        "data": data.map((x) => x.toJson()).toList(),
      };
}

class UtilityPayloadData {
  UtilityPayloadData({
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
  final List<UtilityBillDynamicFieldModel> payload;
  final int seq;
  final String logo;
  final bool customAmt;

  factory UtilityPayloadData.fromJson(Map<String, dynamic> json) {
    return UtilityPayloadData(
      billerCode: json["billerCode"] ?? "",
      billerName: json["billerName"] ?? "",
      utilityType: json["utilityType"] ?? "",
      payload: json["payload"] == null
          ? []
          : List<UtilityBillDynamicFieldModel>.from(jsonDecode(json["payload"])
              .map((x) => UtilityBillDynamicFieldModel.fromJson(x))),
      seq: json["seq"] ?? 0,
      logo: json["logo"] ?? "",
      customAmt: json["customAmt"] ?? false,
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

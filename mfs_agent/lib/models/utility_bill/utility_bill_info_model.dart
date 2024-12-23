class UtilityBillInfoModel {
  UtilityBillInfoModel({
    required this.statusCode,
    required this.message,
    required this.trxRefNo,
    required this.data,
  });

  final String? statusCode;
  final String? message;
  final String? trxRefNo;
  final UtilityBillInfoData? data;

  factory UtilityBillInfoModel.fromJson(Map<String, dynamic> json) {
    return UtilityBillInfoModel(
      statusCode: json["statusCode"] ?? "",
      message: json["message"] ?? "",
      trxRefNo: json["trxRefNo"],
      data: json["data"] == null
          ? null
          : UtilityBillInfoData.fromJson(json["data"]),
    );
  }

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "message": message,
        "trxRefNo": trxRefNo,
        "data": data?.toJson(),
      };
}

class UtilityBillInfoData {
  UtilityBillInfoData({
    required this.title,
    required this.minBillAmount,
    required this.billAmount,
    required this.headerPayload,
    required this.payload,
  });

  final String? title;
  final double? minBillAmount;
  final double? billAmount;
  final List<UtilityBillInfoPayload> headerPayload;
  final List<UtilityBillInfoPayload> payload;

  factory UtilityBillInfoData.fromJson(Map<String, dynamic> json) {
    return UtilityBillInfoData(
      title: json["title"],
      minBillAmount: json["minBillAmount"],
      billAmount: json["billAmount"],
      headerPayload: json["headerPayload"] == null
          ? []
          : List<UtilityBillInfoPayload>.from(json["headerPayload"]!
              .map((x) => UtilityBillInfoPayload.fromJson(x))),
      payload: json["payload"] == null
          ? []
          : List<UtilityBillInfoPayload>.from(
              json["payload"]!.map((x) => UtilityBillInfoPayload.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "title": title,
        "minBillAmount": minBillAmount,
        "billAmount": billAmount,
        "headerPayload": headerPayload.map((x) => x.toJson()).toList(),
        "payload": payload.map((x) => x.toJson()).toList(),
      };
}

class UtilityBillInfoPayload {
  UtilityBillInfoPayload({
    required this.sl,
    required this.label,
    required this.value,
    this.key,
  });

  final int? sl;
  final String? label;
  final String? value;
  final String? key;

  factory UtilityBillInfoPayload.fromJson(Map<String, dynamic> json) {
    return UtilityBillInfoPayload(
      sl: json["sl"],
      label: json["label"],
      value: json["value"],
      key: json["key"],
    );
  }

  Map<String, dynamic> toJson() => {
        "sl": sl,
        "label": label,
        "value": value,
        "key": key,
      };
}

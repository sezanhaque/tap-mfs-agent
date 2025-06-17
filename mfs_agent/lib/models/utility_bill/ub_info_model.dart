class UbInfoModel {
  UbInfoModel({
    required this.statusCode,
    required this.message,
    required this.trxRefNo,
    required this.data,
  });

  final String? statusCode;
  final String? message;
  final String? trxRefNo;
  final UbInfoData? data;

  factory UbInfoModel.fromJson(Map<String, dynamic> json) {
    return UbInfoModel(
      statusCode: json["statusCode"] ?? "",
      message: json["message"] ?? "",
      trxRefNo: json["trxRefNo"],
      data: json["data"] == null ? null : UbInfoData.fromJson(json["data"]),
    );
  }

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "message": message,
        "trxRefNo": trxRefNo,
        "data": data?.toJson(),
      };
}

class UbInfoData {
  UbInfoData({
    required this.title,
    required this.minBillAmount,
    required this.billAmount,
    required this.headerPayload,
    required this.payload,
  });

  final String? title;
  final double? minBillAmount;
  final double? billAmount;
  final List<UbInfoPayload> headerPayload;
  final List<UbInfoPayload> payload;

  factory UbInfoData.fromJson(Map<String, dynamic> json) {
    return UbInfoData(
      title: json["title"],
      minBillAmount: json["minBillAmount"],
      billAmount: json["billAmount"],
      headerPayload: json["headerPayload"] == null
          ? []
          : List<UbInfoPayload>.from(
              json["headerPayload"]!.map((x) => UbInfoPayload.fromJson(x))),
      payload: json["payload"] == null
          ? []
          : List<UbInfoPayload>.from(
              json["payload"]!.map((x) => UbInfoPayload.fromJson(x))),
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

class UbInfoPayload {
  UbInfoPayload({
    required this.sl,
    required this.label,
    required this.value,
    this.key,
  });

  final int? sl;
  final String? label;
  final String? value;
  final String? key;

  factory UbInfoPayload.fromJson(Map<String, dynamic> json) {
    return UbInfoPayload(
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

import 'package:agentapp/util/date_time_util.dart';

class UtilityBillSubmitResponseModel {
  UtilityBillSubmitResponseModel({
    required this.statusCode,
    required this.message,
    required this.trxRefNo,
    required this.data,
  });

  final String? statusCode;
  final String? message;
  final dynamic trxRefNo;
  final Data? data;

  factory UtilityBillSubmitResponseModel.fromJson(Map<String, dynamic> json) {
    return UtilityBillSubmitResponseModel(
      statusCode: json["statusCode"],
      message: json["message"],
      trxRefNo: json["trxRefNo"],
      data: json["data"] == null ? null : Data.fromJson(json["data"]),
    );
  }

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "message": message,
        "trxRefNo": trxRefNo,
        "data": data?.toJson(),
      };
}

class Data {
  Data({
    required this.coreTxCode,
    required this.txDatetime,
  });

  final String? coreTxCode;
  final String? txDatetime;

  factory Data.fromJson(Map<String, dynamic> json) {
    // final DateTime parsedDate = DateTime.parse(json["txDatetime"]);
    // final String formattedDate =
    //     DateTimeUtil.formatDateToString(parsedDate, DateTimeUtil.DATE_FORMAT_1);

    return Data(
      coreTxCode: json["coreTxCode"],
      txDatetime: json["txDatetime"],
    );
  }

  Map<String, dynamic> toJson() => {
        "coreTxCode": coreTxCode,
        "txDatetime": txDatetime,
      };
}

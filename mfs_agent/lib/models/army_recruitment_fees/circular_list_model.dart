import 'circular_list_data_model.dart';

class CircularListModel {
  final int? statusCode;
  final String? message;
  final dynamic trxRefNo;
  final List<CircularListDataModel>? data;

  CircularListModel({
    this.statusCode,
    this.message,
    this.trxRefNo,
    this.data,
  });

  factory CircularListModel.fromJson(Map<String, dynamic> json) =>
      CircularListModel(
        statusCode: json["statusCode"],
        message: json["message"],
        trxRefNo: json["trxRefNo"],
        data: json["data"] == null
            ? []
            : List<CircularListDataModel>.from(json["data"]!.map((x) => CircularListDataModel.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "message": message,
        "trxRefNo": trxRefNo,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

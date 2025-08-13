import 'army_recrt_circular_list_data_model.dart';

class ArmyRecrtCircularListModel {
  final String? statusCode;
  final String? message;
  final String? trxRefNo;
  final List<ArmyRecrtCircularListDataModel>? data;

  ArmyRecrtCircularListModel({
    this.statusCode,
    this.message,
    this.trxRefNo,
    this.data,
  });

  factory ArmyRecrtCircularListModel.fromJson(Map<String, dynamic> json) =>
      ArmyRecrtCircularListModel(
        statusCode: json["statusCode"],
        message: json["message"],
        trxRefNo: json["trxRefNo"],
        data: json["data"] == null
            ? []
            : List<ArmyRecrtCircularListDataModel>.from(json["data"]!
                .map((x) => ArmyRecrtCircularListDataModel.fromJson(x))),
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

import 'army_recrt_get_bill_data_response_model.dart';

class ArmyRecrtGetBillResponseModel {
  final String? statusCode;
  final String? message;
  final String? trxRefNo;
  final ArmyRecrtGetBillDataResponseModel? data;

  ArmyRecrtGetBillResponseModel({
    this.statusCode,
    this.message,
    this.trxRefNo,
    this.data,
  });

  factory ArmyRecrtGetBillResponseModel.fromJson(
          Map<String, dynamic> json) =>
      ArmyRecrtGetBillResponseModel(
        statusCode: json["statusCode"],
        message: json["message"],
        trxRefNo: json["trxRefNo"],
        data: json["data"] == null ? null : ArmyRecrtGetBillDataResponseModel.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "message": message,
        "trxRefNo": trxRefNo,
        "data": data?.toJson(),
      };
}

import 'army_recrt_pay_bill_data_response_model.dart';

class ArmyRecrtPayBillResponseModel {
  final String? statusCode;
  final String? message;
  final String? trxRefNo;
  final ArmyRecrtPayBillDataResponseModel? data;

  ArmyRecrtPayBillResponseModel({
    this.statusCode,
    this.message,
    this.trxRefNo,
    this.data,
  });

  factory ArmyRecrtPayBillResponseModel.fromJson(Map<String, dynamic> json) =>
      ArmyRecrtPayBillResponseModel(
        statusCode: json["statusCode"],
        message: json["message"],
        trxRefNo: json["trxRefNo"],
        data: json["data"] == null
            ? null
            : ArmyRecrtPayBillDataResponseModel.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "message": message,
        "trxRefNo": trxRefNo,
        "data": data?.toJson(),
      };
}

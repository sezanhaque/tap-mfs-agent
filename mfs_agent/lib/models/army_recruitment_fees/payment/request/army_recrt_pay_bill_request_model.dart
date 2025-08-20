import 'army_recrt_pay_bill_data_request_model.dart';

class ArmyRecrtPayBillRequestModel {
  final ArmyRecrtPayBillDataRequestModel data;
  final String notificationNo;
  final String? processId;

  ArmyRecrtPayBillRequestModel({required this.data, required this.notificationNo, this.processId});

  factory ArmyRecrtPayBillRequestModel.fromJson(Map<String, dynamic> json) =>
      ArmyRecrtPayBillRequestModel(
        data: ArmyRecrtPayBillDataRequestModel.fromJson(json["data"]),
        notificationNo: json["notificationNo"],
        processId: json["processId"],
      );

  Map<String, dynamic> toJson() => {
        "data": data.toJson(),
        "notificationNo": notificationNo,
        "processId": processId,
      };
}

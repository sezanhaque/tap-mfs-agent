import 'army_recrt_get_bill_data_request_model.dart';

class ArmyRecrtGetBillRequestModel {
  final ArmyRecrtGetBillDataRequestModel data;
  final String? processId;

  ArmyRecrtGetBillRequestModel({required this.data, this.processId});

  factory ArmyRecrtGetBillRequestModel.fromJson(Map<String, dynamic> json) =>
      ArmyRecrtGetBillRequestModel(
        data: ArmyRecrtGetBillDataRequestModel.fromJson(json["data"]),
        processId: json["processId"],
      );

  Map<String, dynamic> toJson() => {
        "data": data.toJson(),
        "processId": processId,
      };
}

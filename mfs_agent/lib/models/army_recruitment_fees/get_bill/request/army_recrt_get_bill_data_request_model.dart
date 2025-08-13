class ArmyRecrtGetBillDataRequestModel {
  final String applicationCode;
  final String channel;

  ArmyRecrtGetBillDataRequestModel({
    required this.applicationCode,
    required this.channel,
  });

  factory ArmyRecrtGetBillDataRequestModel.fromJson(
          Map<String, dynamic> json) =>
      ArmyRecrtGetBillDataRequestModel(
        applicationCode: json["applicationCode"],
        channel: json["channel"],
      );

  Map<String, dynamic> toJson() => {
        "applicationCode": applicationCode,
        "channel": channel,
      };
}

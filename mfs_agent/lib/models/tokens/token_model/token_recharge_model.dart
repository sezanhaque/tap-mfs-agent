class TokenRechargeModel {
  final String? meterNumber;
  final String? vendingAmount;
  final String? token;
  final String? sequence;
  final String? status;
  final DateTime? requestTime;

  TokenRechargeModel({
    this.meterNumber,
    this.vendingAmount,
    this.token,
    this.sequence,
    this.status,
    this.requestTime,
  });

  factory TokenRechargeModel.fromJson(Map<String, dynamic> json) =>
      TokenRechargeModel(
        meterNumber: json["meterNumber"],
        vendingAmount: json["vendingAmount"],
        token: json["token"],
        sequence: json["sequence"],
        status: json["status"],
        requestTime: json["requestTime"] == null
            ? null
            : DateTime.parse(json["requestTime"]),
      );

  Map<String, dynamic> toJson() => {
        "meterNumber": meterNumber,
        "vendingAmount": vendingAmount,
        "token": token,
        "sequence": sequence,
        "status": status,
        "requestTime": requestTime?.toIso8601String(),
      };

  TokenRechargeModel copyWith({
    String? meterNumber,
    String? vendingAmount,
    String? token,
    String? sequence,
    String? status,
    DateTime? requestTime,
  }) =>
      TokenRechargeModel(
        meterNumber: meterNumber ?? this.meterNumber,
        vendingAmount: vendingAmount ?? this.vendingAmount,
        token: token ?? this.token,
        sequence: sequence ?? this.sequence,
        status: status ?? this.status,
        requestTime: requestTime ?? this.requestTime,
      );
}

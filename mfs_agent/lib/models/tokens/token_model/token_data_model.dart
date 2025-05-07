import 'package:agentapp/models/tokens/token_model/token_recharge_model.dart';

class TokenDataModel {
  final List<TokenRechargeModel>? recharges;

  TokenDataModel({
    this.recharges,
  });

  factory TokenDataModel.fromJson(Map<String, dynamic> json) => TokenDataModel(
        recharges: json["recharges"] == null
            ? []
            : List<TokenRechargeModel>.from(
                json["recharges"]!.map((x) => TokenRechargeModel.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "recharges": recharges == null
            ? []
            : List<dynamic>.from(recharges!.map((x) => x.toJson())),
      };

  TokenDataModel copyWith({
    List<TokenRechargeModel>? recharges,
  }) =>
      TokenDataModel(
        recharges: recharges ?? this.recharges,
      );
}

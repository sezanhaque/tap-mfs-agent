import 'package:json_annotation/json_annotation.dart';

part 'nid_charge_response.g.dart';

/// `/nid_fee_amount` response — the fee payable for the selected NID correction.
///
/// [amount] is `Object?` rather than `num?` on purpose: the call site only ever
/// does `.toString()` on it, and the server's type for `Amount` is unverified, so
/// this keeps the previous untyped behaviour for either a number or a string.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
@JsonSerializable(createToJson: false)
class NidChargeResponse {
  const NidChargeResponse({this.amount, this.message});

  factory NidChargeResponse.fromJson(Map<String, dynamic> json) =>
      _$NidChargeResponseFromJson(json);

  @JsonKey(name: 'Amount')
  final Object? amount;
  final String? message;
}

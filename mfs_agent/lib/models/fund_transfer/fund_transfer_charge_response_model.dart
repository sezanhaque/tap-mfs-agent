import 'package:freezed_annotation/freezed_annotation.dart';

part 'fund_transfer_charge_response_model.freezed.dart';

part 'fund_transfer_charge_response_model.g.dart';

@freezed
sealed class FundTransferChargeResponseModel
    with _$FundTransferChargeResponseModel {
  const factory FundTransferChargeResponseModel({double? transactionFee}) =
      _FundTransferChargeResponseModel;

  factory FundTransferChargeResponseModel.fromJson(Map<String, dynamic> json) =>
      _$FundTransferChargeResponseModelFromJson(json);
}

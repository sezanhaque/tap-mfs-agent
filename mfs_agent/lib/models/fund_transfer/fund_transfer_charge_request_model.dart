import 'package:freezed_annotation/freezed_annotation.dart';

part 'fund_transfer_charge_request_model.freezed.dart';

part 'fund_transfer_charge_request_model.g.dart';

@freezed
sealed class FundTransferChargeRequestModel
    with _$FundTransferChargeRequestModel {
  const factory FundTransferChargeRequestModel({
    required String bankCode,
    required String walletNumber,
    required String amount,
  }) = _FundTransferChargeRequestModel;

  factory FundTransferChargeRequestModel.fromJson(Map<String, dynamic> json) =>
      _$FundTransferChargeRequestModelFromJson(json);
}

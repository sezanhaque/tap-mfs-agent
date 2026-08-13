import 'package:freezed_annotation/freezed_annotation.dart';

part 'fund_transfer_request_model.freezed.dart';

part 'fund_transfer_request_model.g.dart';

@freezed
sealed class FundTransferRequestModel with _$FundTransferRequestModel {
  const factory FundTransferRequestModel({
    required String accountName,
    required String accountNumber,
    required bool isSave,
    required String purpose,
    required String bankCode,
    required String pin,
    required String amount,
  }) = _FundTransferRequestModel;

  factory FundTransferRequestModel.fromJson(Map<String, dynamic> json) =>
      _$FundTransferRequestModelFromJson(json);
}

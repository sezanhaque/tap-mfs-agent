import 'package:freezed_annotation/freezed_annotation.dart';

part 'fund_transfer_response_model.freezed.dart';

part 'fund_transfer_response_model.g.dart';

@freezed
sealed class FundTransferResponseModel with _$FundTransferResponseModel {
  const factory FundTransferResponseModel({
    String? message,
    String? transactionId,
    String? statusCode,
  }) = _FundTransferResponseModel;

  factory FundTransferResponseModel.fromJson(Map<String, dynamic> json) =>
      _$FundTransferResponseModelFromJson(json);
}

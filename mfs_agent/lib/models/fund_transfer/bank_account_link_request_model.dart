import 'package:freezed_annotation/freezed_annotation.dart';

part 'bank_account_link_request_model.freezed.dart';

part 'bank_account_link_request_model.g.dart';

@freezed
sealed class BankAccountLinkRequestModel with _$BankAccountLinkRequestModel {
  const factory BankAccountLinkRequestModel({
    required String accountName,
    required String accountNumber,
    required String bankCode,
  }) = _BankAccountLinkRequestModel;

  factory BankAccountLinkRequestModel.fromJson(Map<String, dynamic> json) => _$BankAccountLinkRequestModelFromJson(json);
}
import 'package:freezed_annotation/freezed_annotation.dart';

part 'bank_account_list_request_model.freezed.dart';

part 'bank_account_list_request_model.g.dart';

@freezed
sealed class BankAccountListRequestModel with _$BankAccountListRequestModel {
  const factory BankAccountListRequestModel({
    required String bankCode,
    required int linkedAccountListType,
  }) = _BankAccountListRequestModel;

  factory BankAccountListRequestModel.fromJson(Map<String, dynamic> json) =>
      _$BankAccountListRequestModelFromJson(json);
}

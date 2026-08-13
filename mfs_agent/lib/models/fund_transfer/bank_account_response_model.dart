import 'package:freezed_annotation/freezed_annotation.dart';

part 'bank_account_response_model.freezed.dart';
part 'bank_account_response_model.g.dart';

@freezed
sealed class BankAccountResponseModel with _$BankAccountResponseModel {
  const factory BankAccountResponseModel({
    String? accountName,
    String? accountNumber,
    String? bankCode,
    String? token,
    String? status,
    String? remark,
  }) = _BankAccountResponseModel;

  factory BankAccountResponseModel.fromJson(Map<String, dynamic> json) =>
      _$BankAccountResponseModelFromJson(json);
}

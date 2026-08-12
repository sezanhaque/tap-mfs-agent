import 'package:freezed_annotation/freezed_annotation.dart';

part 'bank_account_link_response_model.freezed.dart';

part 'bank_account_link_response_model.g.dart';

@freezed
sealed class BankAccountLinkResponseModel with _$BankAccountLinkResponseModel {
  const factory BankAccountLinkResponseModel({
    String? isRedirect,
    String? redirectUrl,
    String? statusCode,
    BankAccountLinkResponseDataModel? data,
  }) = _BankAccountLinkResponseModel;

  factory BankAccountLinkResponseModel.fromJson(Map<String, dynamic> json) => _$BankAccountLinkResponseModelFromJson(json);
}

@freezed
sealed class BankAccountLinkResponseDataModel with _$BankAccountLinkResponseDataModel {
  const factory BankAccountLinkResponseDataModel({
    String? backUrl,
    String? linkUrlFail,
    String? linkUrlSuccess,
}) = _BankAccountLinkResponseDataModel;

  factory BankAccountLinkResponseDataModel.fromJson(Map<String, dynamic> json) => _$BankAccountLinkResponseDataModelFromJson(json);
}
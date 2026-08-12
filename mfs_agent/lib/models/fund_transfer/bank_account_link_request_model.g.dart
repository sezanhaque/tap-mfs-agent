// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bank_account_link_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BankAccountLinkRequestModel _$BankAccountLinkRequestModelFromJson(
  Map<String, dynamic> json,
) => _BankAccountLinkRequestModel(
  accountName: json['accountName'] as String,
  accountNumber: json['accountNumber'] as String,
  bankCode: json['bankCode'] as String,
);

Map<String, dynamic> _$BankAccountLinkRequestModelToJson(
  _BankAccountLinkRequestModel instance,
) => <String, dynamic>{
  'accountName': instance.accountName,
  'accountNumber': instance.accountNumber,
  'bankCode': instance.bankCode,
};

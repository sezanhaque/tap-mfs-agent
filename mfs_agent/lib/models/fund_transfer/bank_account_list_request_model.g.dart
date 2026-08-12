// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bank_account_list_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BankAccountListRequestModel _$BankAccountListRequestModelFromJson(
  Map<String, dynamic> json,
) => _BankAccountListRequestModel(
  bankCode: json['bankCode'] as String,
  linkedAccountListType: (json['linkedAccountListType'] as num).toInt(),
);

Map<String, dynamic> _$BankAccountListRequestModelToJson(
  _BankAccountListRequestModel instance,
) => <String, dynamic>{
  'bankCode': instance.bankCode,
  'linkedAccountListType': instance.linkedAccountListType,
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bank_account_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BankAccountResponseModel _$BankAccountResponseModelFromJson(
  Map<String, dynamic> json,
) => _BankAccountResponseModel(
  accountName: json['accountName'] as String?,
  accountNumber: json['accountNumber'] as String?,
  bankCode: json['bankCode'] as String?,
  token: json['token'] as String?,
  status: json['status'] as String?,
  remark: json['remark'] as String?,
);

Map<String, dynamic> _$BankAccountResponseModelToJson(
  _BankAccountResponseModel instance,
) => <String, dynamic>{
  'accountName': instance.accountName,
  'accountNumber': instance.accountNumber,
  'bankCode': instance.bankCode,
  'token': instance.token,
  'status': instance.status,
  'remark': instance.remark,
};

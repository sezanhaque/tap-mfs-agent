// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fund_transfer_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FundTransferRequestModel _$FundTransferRequestModelFromJson(
  Map<String, dynamic> json,
) => _FundTransferRequestModel(
  accountName: json['accountName'] as String,
  accountNumber: json['accountNumber'] as String,
  isSave: json['isSave'] as bool,
  purpose: json['purpose'] as String,
  bankCode: json['bankCode'] as String,
  pin: json['pin'] as String,
  amount: json['amount'] as String,
);

Map<String, dynamic> _$FundTransferRequestModelToJson(
  _FundTransferRequestModel instance,
) => <String, dynamic>{
  'accountName': instance.accountName,
  'accountNumber': instance.accountNumber,
  'isSave': instance.isSave,
  'purpose': instance.purpose,
  'bankCode': instance.bankCode,
  'pin': instance.pin,
  'amount': instance.amount,
};

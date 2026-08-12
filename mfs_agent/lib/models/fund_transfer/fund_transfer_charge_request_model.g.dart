// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fund_transfer_charge_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FundTransferChargeRequestModel _$FundTransferChargeRequestModelFromJson(
  Map<String, dynamic> json,
) => _FundTransferChargeRequestModel(
  bankCode: json['bankCode'] as String,
  walletNumber: json['walletNumber'] as String,
  amount: json['amount'] as String,
);

Map<String, dynamic> _$FundTransferChargeRequestModelToJson(
  _FundTransferChargeRequestModel instance,
) => <String, dynamic>{
  'bankCode': instance.bankCode,
  'walletNumber': instance.walletNumber,
  'amount': instance.amount,
};

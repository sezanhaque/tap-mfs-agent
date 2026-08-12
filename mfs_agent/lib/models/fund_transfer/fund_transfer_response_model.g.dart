// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fund_transfer_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FundTransferResponseModel _$FundTransferResponseModelFromJson(
  Map<String, dynamic> json,
) => _FundTransferResponseModel(
  message: json['message'] as String?,
  transactionId: json['transactionId'] as String?,
  statusCode: json['statusCode'] as String?,
);

Map<String, dynamic> _$FundTransferResponseModelToJson(
  _FundTransferResponseModel instance,
) => <String, dynamic>{
  'message': instance.message,
  'transactionId': instance.transactionId,
  'statusCode': instance.statusCode,
};

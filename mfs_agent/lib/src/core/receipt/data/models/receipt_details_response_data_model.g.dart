// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'receipt_details_response_data_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ReceiptDetailsResponseDataModel _$ReceiptDetailsResponseDataModelFromJson(
  Map<String, dynamic> json,
) => _ReceiptDetailsResponseDataModel(
  responseCode: json['responseCode'] as String?,
  responseType: json['responseType'] as String?,
  responseMessage: json['responseMessage'] as String?,
  billingData:
      (json['billingData'] as List<dynamic>?)
          ?.map((e) => BillingDataModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <BillingDataModel>[],
  logo: json['logo'] as String? ?? '',
);

Map<String, dynamic> _$ReceiptDetailsResponseDataModelToJson(
  _ReceiptDetailsResponseDataModel instance,
) => <String, dynamic>{
  'responseCode': instance.responseCode,
  'responseType': instance.responseType,
  'responseMessage': instance.responseMessage,
  'billingData': instance.billingData?.map((e) => e.toJson()).toList(),
  'logo': instance.logo,
};

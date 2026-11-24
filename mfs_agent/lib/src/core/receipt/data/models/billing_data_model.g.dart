// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'billing_data_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BillingDataModel _$BillingDataModelFromJson(Map<String, dynamic> json) =>
    _BillingDataModel(
      title: json['title'] as String?,
      billDetails:
          (json['billDetails'] as List<dynamic>?)
              ?.map((e) => BillDetailsModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <BillDetailsModel>[],
    );

Map<String, dynamic> _$BillingDataModelToJson(_BillingDataModel instance) =>
    <String, dynamic>{
      'title': instance.title,
      'billDetails': instance.billDetails?.map((e) => e.toJson()).toList(),
    };

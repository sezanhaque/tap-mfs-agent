// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bank_account_link_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BankAccountLinkResponseModel _$BankAccountLinkResponseModelFromJson(
  Map<String, dynamic> json,
) => _BankAccountLinkResponseModel(
  isRedirect: json['isRedirect'] as String?,
  redirectUrl: json['redirectUrl'] as String?,
  statusCode: json['statusCode'] as String?,
  data: json['data'] == null
      ? null
      : BankAccountLinkResponseDataModel.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$BankAccountLinkResponseModelToJson(
  _BankAccountLinkResponseModel instance,
) => <String, dynamic>{
  'isRedirect': instance.isRedirect,
  'redirectUrl': instance.redirectUrl,
  'statusCode': instance.statusCode,
  'data': instance.data,
};

_BankAccountLinkResponseDataModel _$BankAccountLinkResponseDataModelFromJson(
  Map<String, dynamic> json,
) => _BankAccountLinkResponseDataModel(
  backUrl: json['backUrl'] as String?,
  linkUrlFail: json['linkUrlFail'] as String?,
  linkUrlSuccess: json['linkUrlSuccess'] as String?,
);

Map<String, dynamic> _$BankAccountLinkResponseDataModelToJson(
  _BankAccountLinkResponseDataModel instance,
) => <String, dynamic>{
  'backUrl': instance.backUrl,
  'linkUrlFail': instance.linkUrlFail,
  'linkUrlSuccess': instance.linkUrlSuccess,
};

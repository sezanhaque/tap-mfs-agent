// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'force_update_config_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ForceUpdateConfigResponse _$ForceUpdateConfigResponseFromJson(
  Map<String, dynamic> json,
) => _ForceUpdateConfigResponse(
  serverConfig: json['serverConfig'] == null
      ? null
      : ServerConfig.fromJson(json['serverConfig'] as Map<String, dynamic>),
  clientConfig: json['clientConfig'] == null
      ? null
      : ClientConfig.fromJson(json['clientConfig'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ForceUpdateConfigResponseToJson(
  _ForceUpdateConfigResponse instance,
) => <String, dynamic>{
  'serverConfig': instance.serverConfig,
  'clientConfig': instance.clientConfig,
};

_ClientConfig _$ClientConfigFromJson(Map<String, dynamic> json) =>
    _ClientConfig(
      forceUpdateList: json['forceUpdateList'] == null
          ? null
          : ForceUpdateList.fromJson(
              json['forceUpdateList'] as Map<String, dynamic>,
            ),
      forceUpdateEnabled: json['forceUpdateEnabled'] as bool?,
      hiddenFeatureInfo: json['hiddenFeatureInfo'] == null
          ? null
          : HiddenFeatureInfo.fromJson(
              json['hiddenFeatureInfo'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$ClientConfigToJson(_ClientConfig instance) =>
    <String, dynamic>{
      'forceUpdateList': instance.forceUpdateList,
      'forceUpdateEnabled': instance.forceUpdateEnabled,
      'hiddenFeatureInfo': instance.hiddenFeatureInfo,
    };

_ForceUpdateList _$ForceUpdateListFromJson(Map<String, dynamic> json) =>
    _ForceUpdateList(
      android: json['android'] == null
          ? null
          : Android.fromJson(json['android'] as Map<String, dynamic>),
      huawei: json['huawei'] == null
          ? null
          : Android.fromJson(json['huawei'] as Map<String, dynamic>),
      ios: json['ios'] == null
          ? null
          : Android.fromJson(json['ios'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ForceUpdateListToJson(_ForceUpdateList instance) =>
    <String, dynamic>{
      'android': instance.android,
      'huawei': instance.huawei,
      'ios': instance.ios,
    };

_Android _$AndroidFromJson(Map<String, dynamic> json) => _Android(
  forceUpdateVersion: json['forceUpdateVersion'] as String?,
  blacklistVersion: json['blacklistVersion'] as String?,
  message: json['message'] as String?,
  link: json['link'] as String?,
);

Map<String, dynamic> _$AndroidToJson(_Android instance) => <String, dynamic>{
  'forceUpdateVersion': instance.forceUpdateVersion,
  'blacklistVersion': instance.blacklistVersion,
  'message': instance.message,
  'link': instance.link,
};

_HiddenFeatureInfo _$HiddenFeatureInfoFromJson(Map<String, dynamic> json) =>
    _HiddenFeatureInfo(
      hiddenFeatureVersion: json['hiddenFeatureVersion'] as String?,
      hiddenFeatureStatus: json['hiddenFeatureStatus'] as bool?,
    );

Map<String, dynamic> _$HiddenFeatureInfoToJson(_HiddenFeatureInfo instance) =>
    <String, dynamic>{
      'hiddenFeatureVersion': instance.hiddenFeatureVersion,
      'hiddenFeatureStatus': instance.hiddenFeatureStatus,
    };

_ServerConfig _$ServerConfigFromJson(Map<String, dynamic> json) =>
    _ServerConfig(
      deviceBindingEnabled: json['deviceBindingEnabled'] as bool?,
      serviceInfo: json['serviceInfo'] == null
          ? null
          : ServiceInfo.fromJson(json['serviceInfo'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ServerConfigToJson(_ServerConfig instance) =>
    <String, dynamic>{
      'deviceBindingEnabled': instance.deviceBindingEnabled,
      'serviceInfo': instance.serviceInfo,
    };

_ServiceInfo _$ServiceInfoFromJson(Map<String, dynamic> json) => _ServiceInfo(
  isServiceAvailable: json['isServiceAvailable'] as bool?,
  notificationMessageBn: json['notificationMessageBn'] as String?,
  notificationMessageEn: json['notificationMessageEn'] as String?,
);

Map<String, dynamic> _$ServiceInfoToJson(_ServiceInfo instance) =>
    <String, dynamic>{
      'isServiceAvailable': instance.isServiceAvailable,
      'notificationMessageBn': instance.notificationMessageBn,
      'notificationMessageEn': instance.notificationMessageEn,
    };

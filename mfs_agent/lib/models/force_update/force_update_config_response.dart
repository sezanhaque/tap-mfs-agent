import 'package:freezed_annotation/freezed_annotation.dart';

part 'force_update_config_response.freezed.dart';

part 'force_update_config_response.g.dart';

@freezed
abstract class ForceUpdateConfigResponse with _$ForceUpdateConfigResponse {
  const factory ForceUpdateConfigResponse({
    @JsonKey(name: "serverConfig") ServerConfig? serverConfig,
    @JsonKey(name: "clientConfig") ClientConfig? clientConfig,
  }) = _ForceUpdateConfigResponse;

  factory ForceUpdateConfigResponse.fromJson(Map<String, dynamic> json) =>
      _$ForceUpdateConfigResponseFromJson(json);
}

@freezed
abstract class ClientConfig with _$ClientConfig {
  const factory ClientConfig({
    @JsonKey(name: "forceUpdateList") ForceUpdateList? forceUpdateList,
    @JsonKey(name: "forceUpdateEnabled") bool? forceUpdateEnabled,
    @JsonKey(name: "hiddenFeatureInfo") HiddenFeatureInfo? hiddenFeatureInfo,
  }) = _ClientConfig;

  factory ClientConfig.fromJson(Map<String, dynamic> json) =>
      _$ClientConfigFromJson(json);
}

@freezed
abstract class ForceUpdateList with _$ForceUpdateList {
  const factory ForceUpdateList({
    @JsonKey(name: "android") Android? android,
    @JsonKey(name: "huawei") Android? huawei,
    @JsonKey(name: "ios") Android? ios,
  }) = _ForceUpdateList;

  factory ForceUpdateList.fromJson(Map<String, dynamic> json) =>
      _$ForceUpdateListFromJson(json);
}

@freezed
abstract class Android with _$Android {
  const factory Android({
    @JsonKey(name: "forceUpdateVersion") String? forceUpdateVersion,
    @JsonKey(name: "blacklistVersion") String? blacklistVersion,
    @JsonKey(name: "message") String? message,
    @JsonKey(name: "link") String? link,
  }) = _Android;

  factory Android.fromJson(Map<String, dynamic> json) =>
      _$AndroidFromJson(json);
}

@freezed
abstract class HiddenFeatureInfo with _$HiddenFeatureInfo {
  const factory HiddenFeatureInfo({
    @JsonKey(name: "hiddenFeatureVersion") String? hiddenFeatureVersion,
    @JsonKey(name: "hiddenFeatureStatus") bool? hiddenFeatureStatus,
  }) = _HiddenFeatureInfo;

  factory HiddenFeatureInfo.fromJson(Map<String, dynamic> json) =>
      _$HiddenFeatureInfoFromJson(json);
}

@freezed
abstract class ServerConfig with _$ServerConfig {
  const factory ServerConfig({
    @JsonKey(name: "deviceBindingEnabled") bool? deviceBindingEnabled,
    @JsonKey(name: "serviceInfo") ServiceInfo? serviceInfo,
  }) = _ServerConfig;

  factory ServerConfig.fromJson(Map<String, dynamic> json) =>
      _$ServerConfigFromJson(json);
}

@freezed
abstract class ServiceInfo with _$ServiceInfo {
  const factory ServiceInfo({
    @JsonKey(name: "isServiceAvailable") bool? isServiceAvailable,
    @JsonKey(name: "notificationMessageBn") String? notificationMessageBn,
    @JsonKey(name: "notificationMessageEn") String? notificationMessageEn,
  }) = _ServiceInfo;

  factory ServiceInfo.fromJson(Map<String, dynamic> json) =>
      _$ServiceInfoFromJson(json);
}

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'force_update_config_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ForceUpdateConfigResponse {

@JsonKey(name: "serverConfig") ServerConfig? get serverConfig;@JsonKey(name: "clientConfig") ClientConfig? get clientConfig;
/// Create a copy of ForceUpdateConfigResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ForceUpdateConfigResponseCopyWith<ForceUpdateConfigResponse> get copyWith => _$ForceUpdateConfigResponseCopyWithImpl<ForceUpdateConfigResponse>(this as ForceUpdateConfigResponse, _$identity);

  /// Serializes this ForceUpdateConfigResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ForceUpdateConfigResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ForceUpdateConfigResponse&&(identical(other.serverConfig, _this.serverConfig) || other.serverConfig == _this.serverConfig)&&(identical(other.clientConfig, _this.clientConfig) || other.clientConfig == _this.clientConfig));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ForceUpdateConfigResponse;
  return Object.hash(runtimeType,_this.serverConfig,_this.clientConfig);
}

@override
String toString() {
  final _this = this as ForceUpdateConfigResponse;
  return 'ForceUpdateConfigResponse(serverConfig: ${_this.serverConfig}, clientConfig: ${_this.clientConfig})';
}


}

/// @nodoc
abstract mixin class $ForceUpdateConfigResponseCopyWith<$Res>  {
  factory $ForceUpdateConfigResponseCopyWith(ForceUpdateConfigResponse value, $Res Function(ForceUpdateConfigResponse) _then) = _$ForceUpdateConfigResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "serverConfig") ServerConfig? serverConfig,@JsonKey(name: "clientConfig") ClientConfig? clientConfig
});


$ServerConfigCopyWith<$Res>? get serverConfig;$ClientConfigCopyWith<$Res>? get clientConfig;

}
/// @nodoc
class _$ForceUpdateConfigResponseCopyWithImpl<$Res>
    implements $ForceUpdateConfigResponseCopyWith<$Res> {
  _$ForceUpdateConfigResponseCopyWithImpl(this._self, this._then);

  final ForceUpdateConfigResponse _self;
  final $Res Function(ForceUpdateConfigResponse) _then;

/// Create a copy of ForceUpdateConfigResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? serverConfig = freezed,Object? clientConfig = freezed,}) {
  return _then(ForceUpdateConfigResponse(
serverConfig: freezed == serverConfig ? _self.serverConfig : serverConfig // ignore: cast_nullable_to_non_nullable
as ServerConfig?,clientConfig: freezed == clientConfig ? _self.clientConfig : clientConfig // ignore: cast_nullable_to_non_nullable
as ClientConfig?,
  ));
}
/// Create a copy of ForceUpdateConfigResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ServerConfigCopyWith<$Res>? get serverConfig {
    if (_self.serverConfig == null) {
    return null;
  }

  return $ServerConfigCopyWith<$Res>(_self.serverConfig!, (value) {
    return _then(_self.copyWith(serverConfig: value));
  });
}/// Create a copy of ForceUpdateConfigResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClientConfigCopyWith<$Res>? get clientConfig {
    if (_self.clientConfig == null) {
    return null;
  }

  return $ClientConfigCopyWith<$Res>(_self.clientConfig!, (value) {
    return _then(_self.copyWith(clientConfig: value));
  });
}
}


/// Adds pattern-matching-related methods to [ForceUpdateConfigResponse].
extension ForceUpdateConfigResponsePatterns on ForceUpdateConfigResponse {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ForceUpdateConfigResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ForceUpdateConfigResponse() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ForceUpdateConfigResponse value)  $default,){
final _that = this;
switch (_that) {
case _ForceUpdateConfigResponse():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ForceUpdateConfigResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ForceUpdateConfigResponse() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: "serverConfig")  ServerConfig? serverConfig, @JsonKey(name: "clientConfig")  ClientConfig? clientConfig)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ForceUpdateConfigResponse() when $default != null:
return $default(_that.serverConfig,_that.clientConfig);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: "serverConfig")  ServerConfig? serverConfig, @JsonKey(name: "clientConfig")  ClientConfig? clientConfig)  $default,) {final _that = this;
switch (_that) {
case _ForceUpdateConfigResponse():
return $default(_that.serverConfig,_that.clientConfig);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: "serverConfig")  ServerConfig? serverConfig, @JsonKey(name: "clientConfig")  ClientConfig? clientConfig)?  $default,) {final _that = this;
switch (_that) {
case _ForceUpdateConfigResponse() when $default != null:
return $default(_that.serverConfig,_that.clientConfig);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ForceUpdateConfigResponse implements ForceUpdateConfigResponse {
  const _ForceUpdateConfigResponse({@JsonKey(name: "serverConfig") this.serverConfig, @JsonKey(name: "clientConfig") this.clientConfig});
  factory _ForceUpdateConfigResponse.fromJson(Map<String, dynamic> json) => _$ForceUpdateConfigResponseFromJson(json);

@override@JsonKey(name: "serverConfig") final  ServerConfig? serverConfig;
@override@JsonKey(name: "clientConfig") final  ClientConfig? clientConfig;

/// Create a copy of ForceUpdateConfigResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ForceUpdateConfigResponseCopyWith<_ForceUpdateConfigResponse> get copyWith => __$ForceUpdateConfigResponseCopyWithImpl<_ForceUpdateConfigResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ForceUpdateConfigResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ForceUpdateConfigResponse&&(identical(other.serverConfig, serverConfig) || other.serverConfig == serverConfig)&&(identical(other.clientConfig, clientConfig) || other.clientConfig == clientConfig));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,serverConfig,clientConfig);
}

@override
String toString() {
    return 'ForceUpdateConfigResponse(serverConfig: $serverConfig, clientConfig: $clientConfig)';
}


}

/// @nodoc
abstract mixin class _$ForceUpdateConfigResponseCopyWith<$Res> implements $ForceUpdateConfigResponseCopyWith<$Res> {
  factory _$ForceUpdateConfigResponseCopyWith(_ForceUpdateConfigResponse value, $Res Function(_ForceUpdateConfigResponse) _then) = __$ForceUpdateConfigResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: "serverConfig") ServerConfig? serverConfig,@JsonKey(name: "clientConfig") ClientConfig? clientConfig
});


@override $ServerConfigCopyWith<$Res>? get serverConfig;@override $ClientConfigCopyWith<$Res>? get clientConfig;

}
/// @nodoc
class __$ForceUpdateConfigResponseCopyWithImpl<$Res>
    implements _$ForceUpdateConfigResponseCopyWith<$Res> {
  __$ForceUpdateConfigResponseCopyWithImpl(this._self, this._then);

  final _ForceUpdateConfigResponse _self;
  final $Res Function(_ForceUpdateConfigResponse) _then;

/// Create a copy of ForceUpdateConfigResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? serverConfig = freezed,Object? clientConfig = freezed,}) {
  return _then(_ForceUpdateConfigResponse(
serverConfig: freezed == serverConfig ? _self.serverConfig : serverConfig // ignore: cast_nullable_to_non_nullable
as ServerConfig?,clientConfig: freezed == clientConfig ? _self.clientConfig : clientConfig // ignore: cast_nullable_to_non_nullable
as ClientConfig?,
  ));
}

/// Create a copy of ForceUpdateConfigResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ServerConfigCopyWith<$Res>? get serverConfig {
    if (_self.serverConfig == null) {
    return null;
  }

  return $ServerConfigCopyWith<$Res>(_self.serverConfig!, (value) {
    return _then(_self.copyWith(serverConfig: value));
  });
}/// Create a copy of ForceUpdateConfigResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClientConfigCopyWith<$Res>? get clientConfig {
    if (_self.clientConfig == null) {
    return null;
  }

  return $ClientConfigCopyWith<$Res>(_self.clientConfig!, (value) {
    return _then(_self.copyWith(clientConfig: value));
  });
}
}


/// @nodoc
mixin _$ClientConfig {

@JsonKey(name: "forceUpdateList") ForceUpdateList? get forceUpdateList;@JsonKey(name: "forceUpdateEnabled") bool? get forceUpdateEnabled;@JsonKey(name: "hiddenFeatureInfo") HiddenFeatureInfo? get hiddenFeatureInfo;
/// Create a copy of ClientConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientConfigCopyWith<ClientConfig> get copyWith => _$ClientConfigCopyWithImpl<ClientConfig>(this as ClientConfig, _$identity);

  /// Serializes this ClientConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ClientConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientConfig&&(identical(other.forceUpdateList, _this.forceUpdateList) || other.forceUpdateList == _this.forceUpdateList)&&(identical(other.forceUpdateEnabled, _this.forceUpdateEnabled) || other.forceUpdateEnabled == _this.forceUpdateEnabled)&&(identical(other.hiddenFeatureInfo, _this.hiddenFeatureInfo) || other.hiddenFeatureInfo == _this.hiddenFeatureInfo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClientConfig;
  return Object.hash(runtimeType,_this.forceUpdateList,_this.forceUpdateEnabled,_this.hiddenFeatureInfo);
}

@override
String toString() {
  final _this = this as ClientConfig;
  return 'ClientConfig(forceUpdateList: ${_this.forceUpdateList}, forceUpdateEnabled: ${_this.forceUpdateEnabled}, hiddenFeatureInfo: ${_this.hiddenFeatureInfo})';
}


}

/// @nodoc
abstract mixin class $ClientConfigCopyWith<$Res>  {
  factory $ClientConfigCopyWith(ClientConfig value, $Res Function(ClientConfig) _then) = _$ClientConfigCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "forceUpdateList") ForceUpdateList? forceUpdateList,@JsonKey(name: "forceUpdateEnabled") bool? forceUpdateEnabled,@JsonKey(name: "hiddenFeatureInfo") HiddenFeatureInfo? hiddenFeatureInfo
});


$ForceUpdateListCopyWith<$Res>? get forceUpdateList;$HiddenFeatureInfoCopyWith<$Res>? get hiddenFeatureInfo;

}
/// @nodoc
class _$ClientConfigCopyWithImpl<$Res>
    implements $ClientConfigCopyWith<$Res> {
  _$ClientConfigCopyWithImpl(this._self, this._then);

  final ClientConfig _self;
  final $Res Function(ClientConfig) _then;

/// Create a copy of ClientConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? forceUpdateList = freezed,Object? forceUpdateEnabled = freezed,Object? hiddenFeatureInfo = freezed,}) {
  return _then(ClientConfig(
forceUpdateList: freezed == forceUpdateList ? _self.forceUpdateList : forceUpdateList // ignore: cast_nullable_to_non_nullable
as ForceUpdateList?,forceUpdateEnabled: freezed == forceUpdateEnabled ? _self.forceUpdateEnabled : forceUpdateEnabled // ignore: cast_nullable_to_non_nullable
as bool?,hiddenFeatureInfo: freezed == hiddenFeatureInfo ? _self.hiddenFeatureInfo : hiddenFeatureInfo // ignore: cast_nullable_to_non_nullable
as HiddenFeatureInfo?,
  ));
}
/// Create a copy of ClientConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ForceUpdateListCopyWith<$Res>? get forceUpdateList {
    if (_self.forceUpdateList == null) {
    return null;
  }

  return $ForceUpdateListCopyWith<$Res>(_self.forceUpdateList!, (value) {
    return _then(_self.copyWith(forceUpdateList: value));
  });
}/// Create a copy of ClientConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HiddenFeatureInfoCopyWith<$Res>? get hiddenFeatureInfo {
    if (_self.hiddenFeatureInfo == null) {
    return null;
  }

  return $HiddenFeatureInfoCopyWith<$Res>(_self.hiddenFeatureInfo!, (value) {
    return _then(_self.copyWith(hiddenFeatureInfo: value));
  });
}
}


/// Adds pattern-matching-related methods to [ClientConfig].
extension ClientConfigPatterns on ClientConfig {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientConfig() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientConfig value)  $default,){
final _that = this;
switch (_that) {
case _ClientConfig():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientConfig value)?  $default,){
final _that = this;
switch (_that) {
case _ClientConfig() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: "forceUpdateList")  ForceUpdateList? forceUpdateList, @JsonKey(name: "forceUpdateEnabled")  bool? forceUpdateEnabled, @JsonKey(name: "hiddenFeatureInfo")  HiddenFeatureInfo? hiddenFeatureInfo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientConfig() when $default != null:
return $default(_that.forceUpdateList,_that.forceUpdateEnabled,_that.hiddenFeatureInfo);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: "forceUpdateList")  ForceUpdateList? forceUpdateList, @JsonKey(name: "forceUpdateEnabled")  bool? forceUpdateEnabled, @JsonKey(name: "hiddenFeatureInfo")  HiddenFeatureInfo? hiddenFeatureInfo)  $default,) {final _that = this;
switch (_that) {
case _ClientConfig():
return $default(_that.forceUpdateList,_that.forceUpdateEnabled,_that.hiddenFeatureInfo);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: "forceUpdateList")  ForceUpdateList? forceUpdateList, @JsonKey(name: "forceUpdateEnabled")  bool? forceUpdateEnabled, @JsonKey(name: "hiddenFeatureInfo")  HiddenFeatureInfo? hiddenFeatureInfo)?  $default,) {final _that = this;
switch (_that) {
case _ClientConfig() when $default != null:
return $default(_that.forceUpdateList,_that.forceUpdateEnabled,_that.hiddenFeatureInfo);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ClientConfig implements ClientConfig {
  const _ClientConfig({@JsonKey(name: "forceUpdateList") this.forceUpdateList, @JsonKey(name: "forceUpdateEnabled") this.forceUpdateEnabled, @JsonKey(name: "hiddenFeatureInfo") this.hiddenFeatureInfo});
  factory _ClientConfig.fromJson(Map<String, dynamic> json) => _$ClientConfigFromJson(json);

@override@JsonKey(name: "forceUpdateList") final  ForceUpdateList? forceUpdateList;
@override@JsonKey(name: "forceUpdateEnabled") final  bool? forceUpdateEnabled;
@override@JsonKey(name: "hiddenFeatureInfo") final  HiddenFeatureInfo? hiddenFeatureInfo;

/// Create a copy of ClientConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientConfigCopyWith<_ClientConfig> get copyWith => __$ClientConfigCopyWithImpl<_ClientConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClientConfigToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientConfig&&(identical(other.forceUpdateList, forceUpdateList) || other.forceUpdateList == forceUpdateList)&&(identical(other.forceUpdateEnabled, forceUpdateEnabled) || other.forceUpdateEnabled == forceUpdateEnabled)&&(identical(other.hiddenFeatureInfo, hiddenFeatureInfo) || other.hiddenFeatureInfo == hiddenFeatureInfo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,forceUpdateList,forceUpdateEnabled,hiddenFeatureInfo);
}

@override
String toString() {
    return 'ClientConfig(forceUpdateList: $forceUpdateList, forceUpdateEnabled: $forceUpdateEnabled, hiddenFeatureInfo: $hiddenFeatureInfo)';
}


}

/// @nodoc
abstract mixin class _$ClientConfigCopyWith<$Res> implements $ClientConfigCopyWith<$Res> {
  factory _$ClientConfigCopyWith(_ClientConfig value, $Res Function(_ClientConfig) _then) = __$ClientConfigCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: "forceUpdateList") ForceUpdateList? forceUpdateList,@JsonKey(name: "forceUpdateEnabled") bool? forceUpdateEnabled,@JsonKey(name: "hiddenFeatureInfo") HiddenFeatureInfo? hiddenFeatureInfo
});


@override $ForceUpdateListCopyWith<$Res>? get forceUpdateList;@override $HiddenFeatureInfoCopyWith<$Res>? get hiddenFeatureInfo;

}
/// @nodoc
class __$ClientConfigCopyWithImpl<$Res>
    implements _$ClientConfigCopyWith<$Res> {
  __$ClientConfigCopyWithImpl(this._self, this._then);

  final _ClientConfig _self;
  final $Res Function(_ClientConfig) _then;

/// Create a copy of ClientConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? forceUpdateList = freezed,Object? forceUpdateEnabled = freezed,Object? hiddenFeatureInfo = freezed,}) {
  return _then(_ClientConfig(
forceUpdateList: freezed == forceUpdateList ? _self.forceUpdateList : forceUpdateList // ignore: cast_nullable_to_non_nullable
as ForceUpdateList?,forceUpdateEnabled: freezed == forceUpdateEnabled ? _self.forceUpdateEnabled : forceUpdateEnabled // ignore: cast_nullable_to_non_nullable
as bool?,hiddenFeatureInfo: freezed == hiddenFeatureInfo ? _self.hiddenFeatureInfo : hiddenFeatureInfo // ignore: cast_nullable_to_non_nullable
as HiddenFeatureInfo?,
  ));
}

/// Create a copy of ClientConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ForceUpdateListCopyWith<$Res>? get forceUpdateList {
    if (_self.forceUpdateList == null) {
    return null;
  }

  return $ForceUpdateListCopyWith<$Res>(_self.forceUpdateList!, (value) {
    return _then(_self.copyWith(forceUpdateList: value));
  });
}/// Create a copy of ClientConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HiddenFeatureInfoCopyWith<$Res>? get hiddenFeatureInfo {
    if (_self.hiddenFeatureInfo == null) {
    return null;
  }

  return $HiddenFeatureInfoCopyWith<$Res>(_self.hiddenFeatureInfo!, (value) {
    return _then(_self.copyWith(hiddenFeatureInfo: value));
  });
}
}


/// @nodoc
mixin _$ForceUpdateList {

@JsonKey(name: "android") Android? get android;@JsonKey(name: "huawei") Android? get huawei;@JsonKey(name: "ios") Android? get ios;
/// Create a copy of ForceUpdateList
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ForceUpdateListCopyWith<ForceUpdateList> get copyWith => _$ForceUpdateListCopyWithImpl<ForceUpdateList>(this as ForceUpdateList, _$identity);

  /// Serializes this ForceUpdateList to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ForceUpdateList;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ForceUpdateList&&(identical(other.android, _this.android) || other.android == _this.android)&&(identical(other.huawei, _this.huawei) || other.huawei == _this.huawei)&&(identical(other.ios, _this.ios) || other.ios == _this.ios));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ForceUpdateList;
  return Object.hash(runtimeType,_this.android,_this.huawei,_this.ios);
}

@override
String toString() {
  final _this = this as ForceUpdateList;
  return 'ForceUpdateList(android: ${_this.android}, huawei: ${_this.huawei}, ios: ${_this.ios})';
}


}

/// @nodoc
abstract mixin class $ForceUpdateListCopyWith<$Res>  {
  factory $ForceUpdateListCopyWith(ForceUpdateList value, $Res Function(ForceUpdateList) _then) = _$ForceUpdateListCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "android") Android? android,@JsonKey(name: "huawei") Android? huawei,@JsonKey(name: "ios") Android? ios
});


$AndroidCopyWith<$Res>? get android;$AndroidCopyWith<$Res>? get huawei;$AndroidCopyWith<$Res>? get ios;

}
/// @nodoc
class _$ForceUpdateListCopyWithImpl<$Res>
    implements $ForceUpdateListCopyWith<$Res> {
  _$ForceUpdateListCopyWithImpl(this._self, this._then);

  final ForceUpdateList _self;
  final $Res Function(ForceUpdateList) _then;

/// Create a copy of ForceUpdateList
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? android = freezed,Object? huawei = freezed,Object? ios = freezed,}) {
  return _then(ForceUpdateList(
android: freezed == android ? _self.android : android // ignore: cast_nullable_to_non_nullable
as Android?,huawei: freezed == huawei ? _self.huawei : huawei // ignore: cast_nullable_to_non_nullable
as Android?,ios: freezed == ios ? _self.ios : ios // ignore: cast_nullable_to_non_nullable
as Android?,
  ));
}
/// Create a copy of ForceUpdateList
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AndroidCopyWith<$Res>? get android {
    if (_self.android == null) {
    return null;
  }

  return $AndroidCopyWith<$Res>(_self.android!, (value) {
    return _then(_self.copyWith(android: value));
  });
}/// Create a copy of ForceUpdateList
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AndroidCopyWith<$Res>? get huawei {
    if (_self.huawei == null) {
    return null;
  }

  return $AndroidCopyWith<$Res>(_self.huawei!, (value) {
    return _then(_self.copyWith(huawei: value));
  });
}/// Create a copy of ForceUpdateList
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AndroidCopyWith<$Res>? get ios {
    if (_self.ios == null) {
    return null;
  }

  return $AndroidCopyWith<$Res>(_self.ios!, (value) {
    return _then(_self.copyWith(ios: value));
  });
}
}


/// Adds pattern-matching-related methods to [ForceUpdateList].
extension ForceUpdateListPatterns on ForceUpdateList {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ForceUpdateList value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ForceUpdateList() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ForceUpdateList value)  $default,){
final _that = this;
switch (_that) {
case _ForceUpdateList():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ForceUpdateList value)?  $default,){
final _that = this;
switch (_that) {
case _ForceUpdateList() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: "android")  Android? android, @JsonKey(name: "huawei")  Android? huawei, @JsonKey(name: "ios")  Android? ios)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ForceUpdateList() when $default != null:
return $default(_that.android,_that.huawei,_that.ios);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: "android")  Android? android, @JsonKey(name: "huawei")  Android? huawei, @JsonKey(name: "ios")  Android? ios)  $default,) {final _that = this;
switch (_that) {
case _ForceUpdateList():
return $default(_that.android,_that.huawei,_that.ios);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: "android")  Android? android, @JsonKey(name: "huawei")  Android? huawei, @JsonKey(name: "ios")  Android? ios)?  $default,) {final _that = this;
switch (_that) {
case _ForceUpdateList() when $default != null:
return $default(_that.android,_that.huawei,_that.ios);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ForceUpdateList implements ForceUpdateList {
  const _ForceUpdateList({@JsonKey(name: "android") this.android, @JsonKey(name: "huawei") this.huawei, @JsonKey(name: "ios") this.ios});
  factory _ForceUpdateList.fromJson(Map<String, dynamic> json) => _$ForceUpdateListFromJson(json);

@override@JsonKey(name: "android") final  Android? android;
@override@JsonKey(name: "huawei") final  Android? huawei;
@override@JsonKey(name: "ios") final  Android? ios;

/// Create a copy of ForceUpdateList
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ForceUpdateListCopyWith<_ForceUpdateList> get copyWith => __$ForceUpdateListCopyWithImpl<_ForceUpdateList>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ForceUpdateListToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ForceUpdateList&&(identical(other.android, android) || other.android == android)&&(identical(other.huawei, huawei) || other.huawei == huawei)&&(identical(other.ios, ios) || other.ios == ios));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,android,huawei,ios);
}

@override
String toString() {
    return 'ForceUpdateList(android: $android, huawei: $huawei, ios: $ios)';
}


}

/// @nodoc
abstract mixin class _$ForceUpdateListCopyWith<$Res> implements $ForceUpdateListCopyWith<$Res> {
  factory _$ForceUpdateListCopyWith(_ForceUpdateList value, $Res Function(_ForceUpdateList) _then) = __$ForceUpdateListCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: "android") Android? android,@JsonKey(name: "huawei") Android? huawei,@JsonKey(name: "ios") Android? ios
});


@override $AndroidCopyWith<$Res>? get android;@override $AndroidCopyWith<$Res>? get huawei;@override $AndroidCopyWith<$Res>? get ios;

}
/// @nodoc
class __$ForceUpdateListCopyWithImpl<$Res>
    implements _$ForceUpdateListCopyWith<$Res> {
  __$ForceUpdateListCopyWithImpl(this._self, this._then);

  final _ForceUpdateList _self;
  final $Res Function(_ForceUpdateList) _then;

/// Create a copy of ForceUpdateList
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? android = freezed,Object? huawei = freezed,Object? ios = freezed,}) {
  return _then(_ForceUpdateList(
android: freezed == android ? _self.android : android // ignore: cast_nullable_to_non_nullable
as Android?,huawei: freezed == huawei ? _self.huawei : huawei // ignore: cast_nullable_to_non_nullable
as Android?,ios: freezed == ios ? _self.ios : ios // ignore: cast_nullable_to_non_nullable
as Android?,
  ));
}

/// Create a copy of ForceUpdateList
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AndroidCopyWith<$Res>? get android {
    if (_self.android == null) {
    return null;
  }

  return $AndroidCopyWith<$Res>(_self.android!, (value) {
    return _then(_self.copyWith(android: value));
  });
}/// Create a copy of ForceUpdateList
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AndroidCopyWith<$Res>? get huawei {
    if (_self.huawei == null) {
    return null;
  }

  return $AndroidCopyWith<$Res>(_self.huawei!, (value) {
    return _then(_self.copyWith(huawei: value));
  });
}/// Create a copy of ForceUpdateList
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AndroidCopyWith<$Res>? get ios {
    if (_self.ios == null) {
    return null;
  }

  return $AndroidCopyWith<$Res>(_self.ios!, (value) {
    return _then(_self.copyWith(ios: value));
  });
}
}


/// @nodoc
mixin _$Android {

@JsonKey(name: "forceUpdateVersion") String? get forceUpdateVersion;@JsonKey(name: "blacklistVersion") String? get blacklistVersion;@JsonKey(name: "message") String? get message;@JsonKey(name: "link") String? get link;
/// Create a copy of Android
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AndroidCopyWith<Android> get copyWith => _$AndroidCopyWithImpl<Android>(this as Android, _$identity);

  /// Serializes this Android to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Android;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Android&&(identical(other.forceUpdateVersion, _this.forceUpdateVersion) || other.forceUpdateVersion == _this.forceUpdateVersion)&&(identical(other.blacklistVersion, _this.blacklistVersion) || other.blacklistVersion == _this.blacklistVersion)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.link, _this.link) || other.link == _this.link));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Android;
  return Object.hash(runtimeType,_this.forceUpdateVersion,_this.blacklistVersion,_this.message,_this.link);
}

@override
String toString() {
  final _this = this as Android;
  return 'Android(forceUpdateVersion: ${_this.forceUpdateVersion}, blacklistVersion: ${_this.blacklistVersion}, message: ${_this.message}, link: ${_this.link})';
}


}

/// @nodoc
abstract mixin class $AndroidCopyWith<$Res>  {
  factory $AndroidCopyWith(Android value, $Res Function(Android) _then) = _$AndroidCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "forceUpdateVersion") String? forceUpdateVersion,@JsonKey(name: "blacklistVersion") String? blacklistVersion,@JsonKey(name: "message") String? message,@JsonKey(name: "link") String? link
});




}
/// @nodoc
class _$AndroidCopyWithImpl<$Res>
    implements $AndroidCopyWith<$Res> {
  _$AndroidCopyWithImpl(this._self, this._then);

  final Android _self;
  final $Res Function(Android) _then;

/// Create a copy of Android
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? forceUpdateVersion = freezed,Object? blacklistVersion = freezed,Object? message = freezed,Object? link = freezed,}) {
  return _then(Android(
forceUpdateVersion: freezed == forceUpdateVersion ? _self.forceUpdateVersion : forceUpdateVersion // ignore: cast_nullable_to_non_nullable
as String?,blacklistVersion: freezed == blacklistVersion ? _self.blacklistVersion : blacklistVersion // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,link: freezed == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Android].
extension AndroidPatterns on Android {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Android value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Android() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Android value)  $default,){
final _that = this;
switch (_that) {
case _Android():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Android value)?  $default,){
final _that = this;
switch (_that) {
case _Android() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: "forceUpdateVersion")  String? forceUpdateVersion, @JsonKey(name: "blacklistVersion")  String? blacklistVersion, @JsonKey(name: "message")  String? message, @JsonKey(name: "link")  String? link)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Android() when $default != null:
return $default(_that.forceUpdateVersion,_that.blacklistVersion,_that.message,_that.link);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: "forceUpdateVersion")  String? forceUpdateVersion, @JsonKey(name: "blacklistVersion")  String? blacklistVersion, @JsonKey(name: "message")  String? message, @JsonKey(name: "link")  String? link)  $default,) {final _that = this;
switch (_that) {
case _Android():
return $default(_that.forceUpdateVersion,_that.blacklistVersion,_that.message,_that.link);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: "forceUpdateVersion")  String? forceUpdateVersion, @JsonKey(name: "blacklistVersion")  String? blacklistVersion, @JsonKey(name: "message")  String? message, @JsonKey(name: "link")  String? link)?  $default,) {final _that = this;
switch (_that) {
case _Android() when $default != null:
return $default(_that.forceUpdateVersion,_that.blacklistVersion,_that.message,_that.link);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Android implements Android {
  const _Android({@JsonKey(name: "forceUpdateVersion") this.forceUpdateVersion, @JsonKey(name: "blacklistVersion") this.blacklistVersion, @JsonKey(name: "message") this.message, @JsonKey(name: "link") this.link});
  factory _Android.fromJson(Map<String, dynamic> json) => _$AndroidFromJson(json);

@override@JsonKey(name: "forceUpdateVersion") final  String? forceUpdateVersion;
@override@JsonKey(name: "blacklistVersion") final  String? blacklistVersion;
@override@JsonKey(name: "message") final  String? message;
@override@JsonKey(name: "link") final  String? link;

/// Create a copy of Android
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AndroidCopyWith<_Android> get copyWith => __$AndroidCopyWithImpl<_Android>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AndroidToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Android&&(identical(other.forceUpdateVersion, forceUpdateVersion) || other.forceUpdateVersion == forceUpdateVersion)&&(identical(other.blacklistVersion, blacklistVersion) || other.blacklistVersion == blacklistVersion)&&(identical(other.message, message) || other.message == message)&&(identical(other.link, link) || other.link == link));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,forceUpdateVersion,blacklistVersion,message,link);
}

@override
String toString() {
    return 'Android(forceUpdateVersion: $forceUpdateVersion, blacklistVersion: $blacklistVersion, message: $message, link: $link)';
}


}

/// @nodoc
abstract mixin class _$AndroidCopyWith<$Res> implements $AndroidCopyWith<$Res> {
  factory _$AndroidCopyWith(_Android value, $Res Function(_Android) _then) = __$AndroidCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: "forceUpdateVersion") String? forceUpdateVersion,@JsonKey(name: "blacklistVersion") String? blacklistVersion,@JsonKey(name: "message") String? message,@JsonKey(name: "link") String? link
});




}
/// @nodoc
class __$AndroidCopyWithImpl<$Res>
    implements _$AndroidCopyWith<$Res> {
  __$AndroidCopyWithImpl(this._self, this._then);

  final _Android _self;
  final $Res Function(_Android) _then;

/// Create a copy of Android
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? forceUpdateVersion = freezed,Object? blacklistVersion = freezed,Object? message = freezed,Object? link = freezed,}) {
  return _then(_Android(
forceUpdateVersion: freezed == forceUpdateVersion ? _self.forceUpdateVersion : forceUpdateVersion // ignore: cast_nullable_to_non_nullable
as String?,blacklistVersion: freezed == blacklistVersion ? _self.blacklistVersion : blacklistVersion // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,link: freezed == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$HiddenFeatureInfo {

@JsonKey(name: "hiddenFeatureVersion") String? get hiddenFeatureVersion;@JsonKey(name: "hiddenFeatureStatus") bool? get hiddenFeatureStatus;
/// Create a copy of HiddenFeatureInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HiddenFeatureInfoCopyWith<HiddenFeatureInfo> get copyWith => _$HiddenFeatureInfoCopyWithImpl<HiddenFeatureInfo>(this as HiddenFeatureInfo, _$identity);

  /// Serializes this HiddenFeatureInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HiddenFeatureInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HiddenFeatureInfo&&(identical(other.hiddenFeatureVersion, _this.hiddenFeatureVersion) || other.hiddenFeatureVersion == _this.hiddenFeatureVersion)&&(identical(other.hiddenFeatureStatus, _this.hiddenFeatureStatus) || other.hiddenFeatureStatus == _this.hiddenFeatureStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HiddenFeatureInfo;
  return Object.hash(runtimeType,_this.hiddenFeatureVersion,_this.hiddenFeatureStatus);
}

@override
String toString() {
  final _this = this as HiddenFeatureInfo;
  return 'HiddenFeatureInfo(hiddenFeatureVersion: ${_this.hiddenFeatureVersion}, hiddenFeatureStatus: ${_this.hiddenFeatureStatus})';
}


}

/// @nodoc
abstract mixin class $HiddenFeatureInfoCopyWith<$Res>  {
  factory $HiddenFeatureInfoCopyWith(HiddenFeatureInfo value, $Res Function(HiddenFeatureInfo) _then) = _$HiddenFeatureInfoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "hiddenFeatureVersion") String? hiddenFeatureVersion,@JsonKey(name: "hiddenFeatureStatus") bool? hiddenFeatureStatus
});




}
/// @nodoc
class _$HiddenFeatureInfoCopyWithImpl<$Res>
    implements $HiddenFeatureInfoCopyWith<$Res> {
  _$HiddenFeatureInfoCopyWithImpl(this._self, this._then);

  final HiddenFeatureInfo _self;
  final $Res Function(HiddenFeatureInfo) _then;

/// Create a copy of HiddenFeatureInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? hiddenFeatureVersion = freezed,Object? hiddenFeatureStatus = freezed,}) {
  return _then(HiddenFeatureInfo(
hiddenFeatureVersion: freezed == hiddenFeatureVersion ? _self.hiddenFeatureVersion : hiddenFeatureVersion // ignore: cast_nullable_to_non_nullable
as String?,hiddenFeatureStatus: freezed == hiddenFeatureStatus ? _self.hiddenFeatureStatus : hiddenFeatureStatus // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [HiddenFeatureInfo].
extension HiddenFeatureInfoPatterns on HiddenFeatureInfo {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HiddenFeatureInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HiddenFeatureInfo() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HiddenFeatureInfo value)  $default,){
final _that = this;
switch (_that) {
case _HiddenFeatureInfo():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HiddenFeatureInfo value)?  $default,){
final _that = this;
switch (_that) {
case _HiddenFeatureInfo() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: "hiddenFeatureVersion")  String? hiddenFeatureVersion, @JsonKey(name: "hiddenFeatureStatus")  bool? hiddenFeatureStatus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HiddenFeatureInfo() when $default != null:
return $default(_that.hiddenFeatureVersion,_that.hiddenFeatureStatus);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: "hiddenFeatureVersion")  String? hiddenFeatureVersion, @JsonKey(name: "hiddenFeatureStatus")  bool? hiddenFeatureStatus)  $default,) {final _that = this;
switch (_that) {
case _HiddenFeatureInfo():
return $default(_that.hiddenFeatureVersion,_that.hiddenFeatureStatus);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: "hiddenFeatureVersion")  String? hiddenFeatureVersion, @JsonKey(name: "hiddenFeatureStatus")  bool? hiddenFeatureStatus)?  $default,) {final _that = this;
switch (_that) {
case _HiddenFeatureInfo() when $default != null:
return $default(_that.hiddenFeatureVersion,_that.hiddenFeatureStatus);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HiddenFeatureInfo implements HiddenFeatureInfo {
  const _HiddenFeatureInfo({@JsonKey(name: "hiddenFeatureVersion") this.hiddenFeatureVersion, @JsonKey(name: "hiddenFeatureStatus") this.hiddenFeatureStatus});
  factory _HiddenFeatureInfo.fromJson(Map<String, dynamic> json) => _$HiddenFeatureInfoFromJson(json);

@override@JsonKey(name: "hiddenFeatureVersion") final  String? hiddenFeatureVersion;
@override@JsonKey(name: "hiddenFeatureStatus") final  bool? hiddenFeatureStatus;

/// Create a copy of HiddenFeatureInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HiddenFeatureInfoCopyWith<_HiddenFeatureInfo> get copyWith => __$HiddenFeatureInfoCopyWithImpl<_HiddenFeatureInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HiddenFeatureInfoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HiddenFeatureInfo&&(identical(other.hiddenFeatureVersion, hiddenFeatureVersion) || other.hiddenFeatureVersion == hiddenFeatureVersion)&&(identical(other.hiddenFeatureStatus, hiddenFeatureStatus) || other.hiddenFeatureStatus == hiddenFeatureStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,hiddenFeatureVersion,hiddenFeatureStatus);
}

@override
String toString() {
    return 'HiddenFeatureInfo(hiddenFeatureVersion: $hiddenFeatureVersion, hiddenFeatureStatus: $hiddenFeatureStatus)';
}


}

/// @nodoc
abstract mixin class _$HiddenFeatureInfoCopyWith<$Res> implements $HiddenFeatureInfoCopyWith<$Res> {
  factory _$HiddenFeatureInfoCopyWith(_HiddenFeatureInfo value, $Res Function(_HiddenFeatureInfo) _then) = __$HiddenFeatureInfoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: "hiddenFeatureVersion") String? hiddenFeatureVersion,@JsonKey(name: "hiddenFeatureStatus") bool? hiddenFeatureStatus
});




}
/// @nodoc
class __$HiddenFeatureInfoCopyWithImpl<$Res>
    implements _$HiddenFeatureInfoCopyWith<$Res> {
  __$HiddenFeatureInfoCopyWithImpl(this._self, this._then);

  final _HiddenFeatureInfo _self;
  final $Res Function(_HiddenFeatureInfo) _then;

/// Create a copy of HiddenFeatureInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? hiddenFeatureVersion = freezed,Object? hiddenFeatureStatus = freezed,}) {
  return _then(_HiddenFeatureInfo(
hiddenFeatureVersion: freezed == hiddenFeatureVersion ? _self.hiddenFeatureVersion : hiddenFeatureVersion // ignore: cast_nullable_to_non_nullable
as String?,hiddenFeatureStatus: freezed == hiddenFeatureStatus ? _self.hiddenFeatureStatus : hiddenFeatureStatus // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}


/// @nodoc
mixin _$ServerConfig {

@JsonKey(name: "deviceBindingEnabled") bool? get deviceBindingEnabled;@JsonKey(name: "serviceInfo") ServiceInfo? get serviceInfo;
/// Create a copy of ServerConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServerConfigCopyWith<ServerConfig> get copyWith => _$ServerConfigCopyWithImpl<ServerConfig>(this as ServerConfig, _$identity);

  /// Serializes this ServerConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ServerConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServerConfig&&(identical(other.deviceBindingEnabled, _this.deviceBindingEnabled) || other.deviceBindingEnabled == _this.deviceBindingEnabled)&&(identical(other.serviceInfo, _this.serviceInfo) || other.serviceInfo == _this.serviceInfo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ServerConfig;
  return Object.hash(runtimeType,_this.deviceBindingEnabled,_this.serviceInfo);
}

@override
String toString() {
  final _this = this as ServerConfig;
  return 'ServerConfig(deviceBindingEnabled: ${_this.deviceBindingEnabled}, serviceInfo: ${_this.serviceInfo})';
}


}

/// @nodoc
abstract mixin class $ServerConfigCopyWith<$Res>  {
  factory $ServerConfigCopyWith(ServerConfig value, $Res Function(ServerConfig) _then) = _$ServerConfigCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "deviceBindingEnabled") bool? deviceBindingEnabled,@JsonKey(name: "serviceInfo") ServiceInfo? serviceInfo
});


$ServiceInfoCopyWith<$Res>? get serviceInfo;

}
/// @nodoc
class _$ServerConfigCopyWithImpl<$Res>
    implements $ServerConfigCopyWith<$Res> {
  _$ServerConfigCopyWithImpl(this._self, this._then);

  final ServerConfig _self;
  final $Res Function(ServerConfig) _then;

/// Create a copy of ServerConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? deviceBindingEnabled = freezed,Object? serviceInfo = freezed,}) {
  return _then(ServerConfig(
deviceBindingEnabled: freezed == deviceBindingEnabled ? _self.deviceBindingEnabled : deviceBindingEnabled // ignore: cast_nullable_to_non_nullable
as bool?,serviceInfo: freezed == serviceInfo ? _self.serviceInfo : serviceInfo // ignore: cast_nullable_to_non_nullable
as ServiceInfo?,
  ));
}
/// Create a copy of ServerConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ServiceInfoCopyWith<$Res>? get serviceInfo {
    if (_self.serviceInfo == null) {
    return null;
  }

  return $ServiceInfoCopyWith<$Res>(_self.serviceInfo!, (value) {
    return _then(_self.copyWith(serviceInfo: value));
  });
}
}


/// Adds pattern-matching-related methods to [ServerConfig].
extension ServerConfigPatterns on ServerConfig {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServerConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServerConfig() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServerConfig value)  $default,){
final _that = this;
switch (_that) {
case _ServerConfig():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServerConfig value)?  $default,){
final _that = this;
switch (_that) {
case _ServerConfig() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: "deviceBindingEnabled")  bool? deviceBindingEnabled, @JsonKey(name: "serviceInfo")  ServiceInfo? serviceInfo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServerConfig() when $default != null:
return $default(_that.deviceBindingEnabled,_that.serviceInfo);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: "deviceBindingEnabled")  bool? deviceBindingEnabled, @JsonKey(name: "serviceInfo")  ServiceInfo? serviceInfo)  $default,) {final _that = this;
switch (_that) {
case _ServerConfig():
return $default(_that.deviceBindingEnabled,_that.serviceInfo);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: "deviceBindingEnabled")  bool? deviceBindingEnabled, @JsonKey(name: "serviceInfo")  ServiceInfo? serviceInfo)?  $default,) {final _that = this;
switch (_that) {
case _ServerConfig() when $default != null:
return $default(_that.deviceBindingEnabled,_that.serviceInfo);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ServerConfig implements ServerConfig {
  const _ServerConfig({@JsonKey(name: "deviceBindingEnabled") this.deviceBindingEnabled, @JsonKey(name: "serviceInfo") this.serviceInfo});
  factory _ServerConfig.fromJson(Map<String, dynamic> json) => _$ServerConfigFromJson(json);

@override@JsonKey(name: "deviceBindingEnabled") final  bool? deviceBindingEnabled;
@override@JsonKey(name: "serviceInfo") final  ServiceInfo? serviceInfo;

/// Create a copy of ServerConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServerConfigCopyWith<_ServerConfig> get copyWith => __$ServerConfigCopyWithImpl<_ServerConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ServerConfigToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServerConfig&&(identical(other.deviceBindingEnabled, deviceBindingEnabled) || other.deviceBindingEnabled == deviceBindingEnabled)&&(identical(other.serviceInfo, serviceInfo) || other.serviceInfo == serviceInfo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,deviceBindingEnabled,serviceInfo);
}

@override
String toString() {
    return 'ServerConfig(deviceBindingEnabled: $deviceBindingEnabled, serviceInfo: $serviceInfo)';
}


}

/// @nodoc
abstract mixin class _$ServerConfigCopyWith<$Res> implements $ServerConfigCopyWith<$Res> {
  factory _$ServerConfigCopyWith(_ServerConfig value, $Res Function(_ServerConfig) _then) = __$ServerConfigCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: "deviceBindingEnabled") bool? deviceBindingEnabled,@JsonKey(name: "serviceInfo") ServiceInfo? serviceInfo
});


@override $ServiceInfoCopyWith<$Res>? get serviceInfo;

}
/// @nodoc
class __$ServerConfigCopyWithImpl<$Res>
    implements _$ServerConfigCopyWith<$Res> {
  __$ServerConfigCopyWithImpl(this._self, this._then);

  final _ServerConfig _self;
  final $Res Function(_ServerConfig) _then;

/// Create a copy of ServerConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? deviceBindingEnabled = freezed,Object? serviceInfo = freezed,}) {
  return _then(_ServerConfig(
deviceBindingEnabled: freezed == deviceBindingEnabled ? _self.deviceBindingEnabled : deviceBindingEnabled // ignore: cast_nullable_to_non_nullable
as bool?,serviceInfo: freezed == serviceInfo ? _self.serviceInfo : serviceInfo // ignore: cast_nullable_to_non_nullable
as ServiceInfo?,
  ));
}

/// Create a copy of ServerConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ServiceInfoCopyWith<$Res>? get serviceInfo {
    if (_self.serviceInfo == null) {
    return null;
  }

  return $ServiceInfoCopyWith<$Res>(_self.serviceInfo!, (value) {
    return _then(_self.copyWith(serviceInfo: value));
  });
}
}


/// @nodoc
mixin _$ServiceInfo {

@JsonKey(name: "isServiceAvailable") bool? get isServiceAvailable;@JsonKey(name: "notificationMessageBn") String? get notificationMessageBn;@JsonKey(name: "notificationMessageEn") String? get notificationMessageEn;
/// Create a copy of ServiceInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceInfoCopyWith<ServiceInfo> get copyWith => _$ServiceInfoCopyWithImpl<ServiceInfo>(this as ServiceInfo, _$identity);

  /// Serializes this ServiceInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ServiceInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceInfo&&(identical(other.isServiceAvailable, _this.isServiceAvailable) || other.isServiceAvailable == _this.isServiceAvailable)&&(identical(other.notificationMessageBn, _this.notificationMessageBn) || other.notificationMessageBn == _this.notificationMessageBn)&&(identical(other.notificationMessageEn, _this.notificationMessageEn) || other.notificationMessageEn == _this.notificationMessageEn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ServiceInfo;
  return Object.hash(runtimeType,_this.isServiceAvailable,_this.notificationMessageBn,_this.notificationMessageEn);
}

@override
String toString() {
  final _this = this as ServiceInfo;
  return 'ServiceInfo(isServiceAvailable: ${_this.isServiceAvailable}, notificationMessageBn: ${_this.notificationMessageBn}, notificationMessageEn: ${_this.notificationMessageEn})';
}


}

/// @nodoc
abstract mixin class $ServiceInfoCopyWith<$Res>  {
  factory $ServiceInfoCopyWith(ServiceInfo value, $Res Function(ServiceInfo) _then) = _$ServiceInfoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "isServiceAvailable") bool? isServiceAvailable,@JsonKey(name: "notificationMessageBn") String? notificationMessageBn,@JsonKey(name: "notificationMessageEn") String? notificationMessageEn
});




}
/// @nodoc
class _$ServiceInfoCopyWithImpl<$Res>
    implements $ServiceInfoCopyWith<$Res> {
  _$ServiceInfoCopyWithImpl(this._self, this._then);

  final ServiceInfo _self;
  final $Res Function(ServiceInfo) _then;

/// Create a copy of ServiceInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isServiceAvailable = freezed,Object? notificationMessageBn = freezed,Object? notificationMessageEn = freezed,}) {
  return _then(ServiceInfo(
isServiceAvailable: freezed == isServiceAvailable ? _self.isServiceAvailable : isServiceAvailable // ignore: cast_nullable_to_non_nullable
as bool?,notificationMessageBn: freezed == notificationMessageBn ? _self.notificationMessageBn : notificationMessageBn // ignore: cast_nullable_to_non_nullable
as String?,notificationMessageEn: freezed == notificationMessageEn ? _self.notificationMessageEn : notificationMessageEn // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ServiceInfo].
extension ServiceInfoPatterns on ServiceInfo {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServiceInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServiceInfo() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServiceInfo value)  $default,){
final _that = this;
switch (_that) {
case _ServiceInfo():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServiceInfo value)?  $default,){
final _that = this;
switch (_that) {
case _ServiceInfo() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: "isServiceAvailable")  bool? isServiceAvailable, @JsonKey(name: "notificationMessageBn")  String? notificationMessageBn, @JsonKey(name: "notificationMessageEn")  String? notificationMessageEn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceInfo() when $default != null:
return $default(_that.isServiceAvailable,_that.notificationMessageBn,_that.notificationMessageEn);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: "isServiceAvailable")  bool? isServiceAvailable, @JsonKey(name: "notificationMessageBn")  String? notificationMessageBn, @JsonKey(name: "notificationMessageEn")  String? notificationMessageEn)  $default,) {final _that = this;
switch (_that) {
case _ServiceInfo():
return $default(_that.isServiceAvailable,_that.notificationMessageBn,_that.notificationMessageEn);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: "isServiceAvailable")  bool? isServiceAvailable, @JsonKey(name: "notificationMessageBn")  String? notificationMessageBn, @JsonKey(name: "notificationMessageEn")  String? notificationMessageEn)?  $default,) {final _that = this;
switch (_that) {
case _ServiceInfo() when $default != null:
return $default(_that.isServiceAvailable,_that.notificationMessageBn,_that.notificationMessageEn);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ServiceInfo implements ServiceInfo {
  const _ServiceInfo({@JsonKey(name: "isServiceAvailable") this.isServiceAvailable, @JsonKey(name: "notificationMessageBn") this.notificationMessageBn, @JsonKey(name: "notificationMessageEn") this.notificationMessageEn});
  factory _ServiceInfo.fromJson(Map<String, dynamic> json) => _$ServiceInfoFromJson(json);

@override@JsonKey(name: "isServiceAvailable") final  bool? isServiceAvailable;
@override@JsonKey(name: "notificationMessageBn") final  String? notificationMessageBn;
@override@JsonKey(name: "notificationMessageEn") final  String? notificationMessageEn;

/// Create a copy of ServiceInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceInfoCopyWith<_ServiceInfo> get copyWith => __$ServiceInfoCopyWithImpl<_ServiceInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ServiceInfoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceInfo&&(identical(other.isServiceAvailable, isServiceAvailable) || other.isServiceAvailable == isServiceAvailable)&&(identical(other.notificationMessageBn, notificationMessageBn) || other.notificationMessageBn == notificationMessageBn)&&(identical(other.notificationMessageEn, notificationMessageEn) || other.notificationMessageEn == notificationMessageEn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,isServiceAvailable,notificationMessageBn,notificationMessageEn);
}

@override
String toString() {
    return 'ServiceInfo(isServiceAvailable: $isServiceAvailable, notificationMessageBn: $notificationMessageBn, notificationMessageEn: $notificationMessageEn)';
}


}

/// @nodoc
abstract mixin class _$ServiceInfoCopyWith<$Res> implements $ServiceInfoCopyWith<$Res> {
  factory _$ServiceInfoCopyWith(_ServiceInfo value, $Res Function(_ServiceInfo) _then) = __$ServiceInfoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: "isServiceAvailable") bool? isServiceAvailable,@JsonKey(name: "notificationMessageBn") String? notificationMessageBn,@JsonKey(name: "notificationMessageEn") String? notificationMessageEn
});




}
/// @nodoc
class __$ServiceInfoCopyWithImpl<$Res>
    implements _$ServiceInfoCopyWith<$Res> {
  __$ServiceInfoCopyWithImpl(this._self, this._then);

  final _ServiceInfo _self;
  final $Res Function(_ServiceInfo) _then;

/// Create a copy of ServiceInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isServiceAvailable = freezed,Object? notificationMessageBn = freezed,Object? notificationMessageEn = freezed,}) {
  return _then(_ServiceInfo(
isServiceAvailable: freezed == isServiceAvailable ? _self.isServiceAvailable : isServiceAvailable // ignore: cast_nullable_to_non_nullable
as bool?,notificationMessageBn: freezed == notificationMessageBn ? _self.notificationMessageBn : notificationMessageBn // ignore: cast_nullable_to_non_nullable
as String?,notificationMessageEn: freezed == notificationMessageEn ? _self.notificationMessageEn : notificationMessageEn // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bank_account_link_response_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BankAccountLinkResponseModel {

 String? get isRedirect; String? get redirectUrl; String? get statusCode; BankAccountLinkResponseDataModel? get data;
/// Create a copy of BankAccountLinkResponseModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BankAccountLinkResponseModelCopyWith<BankAccountLinkResponseModel> get copyWith => _$BankAccountLinkResponseModelCopyWithImpl<BankAccountLinkResponseModel>(this as BankAccountLinkResponseModel, _$identity);

  /// Serializes this BankAccountLinkResponseModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BankAccountLinkResponseModel&&(identical(other.isRedirect, isRedirect) || other.isRedirect == isRedirect)&&(identical(other.redirectUrl, redirectUrl) || other.redirectUrl == redirectUrl)&&(identical(other.statusCode, statusCode) || other.statusCode == statusCode)&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,isRedirect,redirectUrl,statusCode,data);

@override
String toString() {
  return 'BankAccountLinkResponseModel(isRedirect: $isRedirect, redirectUrl: $redirectUrl, statusCode: $statusCode, data: $data)';
}


}

/// @nodoc
abstract mixin class $BankAccountLinkResponseModelCopyWith<$Res>  {
  factory $BankAccountLinkResponseModelCopyWith(BankAccountLinkResponseModel value, $Res Function(BankAccountLinkResponseModel) _then) = _$BankAccountLinkResponseModelCopyWithImpl;
@useResult
$Res call({
 String? isRedirect, String? redirectUrl, String? statusCode, BankAccountLinkResponseDataModel? data
});


$BankAccountLinkResponseDataModelCopyWith<$Res>? get data;

}
/// @nodoc
class _$BankAccountLinkResponseModelCopyWithImpl<$Res>
    implements $BankAccountLinkResponseModelCopyWith<$Res> {
  _$BankAccountLinkResponseModelCopyWithImpl(this._self, this._then);

  final BankAccountLinkResponseModel _self;
  final $Res Function(BankAccountLinkResponseModel) _then;

/// Create a copy of BankAccountLinkResponseModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isRedirect = freezed,Object? redirectUrl = freezed,Object? statusCode = freezed,Object? data = freezed,}) {
  return _then(_self.copyWith(
isRedirect: freezed == isRedirect ? _self.isRedirect : isRedirect // ignore: cast_nullable_to_non_nullable
as String?,redirectUrl: freezed == redirectUrl ? _self.redirectUrl : redirectUrl // ignore: cast_nullable_to_non_nullable
as String?,statusCode: freezed == statusCode ? _self.statusCode : statusCode // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as BankAccountLinkResponseDataModel?,
  ));
}
/// Create a copy of BankAccountLinkResponseModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BankAccountLinkResponseDataModelCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $BankAccountLinkResponseDataModelCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [BankAccountLinkResponseModel].
extension BankAccountLinkResponseModelPatterns on BankAccountLinkResponseModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BankAccountLinkResponseModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BankAccountLinkResponseModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BankAccountLinkResponseModel value)  $default,){
final _that = this;
switch (_that) {
case _BankAccountLinkResponseModel():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BankAccountLinkResponseModel value)?  $default,){
final _that = this;
switch (_that) {
case _BankAccountLinkResponseModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? isRedirect,  String? redirectUrl,  String? statusCode,  BankAccountLinkResponseDataModel? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BankAccountLinkResponseModel() when $default != null:
return $default(_that.isRedirect,_that.redirectUrl,_that.statusCode,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? isRedirect,  String? redirectUrl,  String? statusCode,  BankAccountLinkResponseDataModel? data)  $default,) {final _that = this;
switch (_that) {
case _BankAccountLinkResponseModel():
return $default(_that.isRedirect,_that.redirectUrl,_that.statusCode,_that.data);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? isRedirect,  String? redirectUrl,  String? statusCode,  BankAccountLinkResponseDataModel? data)?  $default,) {final _that = this;
switch (_that) {
case _BankAccountLinkResponseModel() when $default != null:
return $default(_that.isRedirect,_that.redirectUrl,_that.statusCode,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BankAccountLinkResponseModel implements BankAccountLinkResponseModel {
  const _BankAccountLinkResponseModel({this.isRedirect, this.redirectUrl, this.statusCode, this.data});
  factory _BankAccountLinkResponseModel.fromJson(Map<String, dynamic> json) => _$BankAccountLinkResponseModelFromJson(json);

@override final  String? isRedirect;
@override final  String? redirectUrl;
@override final  String? statusCode;
@override final  BankAccountLinkResponseDataModel? data;

/// Create a copy of BankAccountLinkResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BankAccountLinkResponseModelCopyWith<_BankAccountLinkResponseModel> get copyWith => __$BankAccountLinkResponseModelCopyWithImpl<_BankAccountLinkResponseModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BankAccountLinkResponseModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BankAccountLinkResponseModel&&(identical(other.isRedirect, isRedirect) || other.isRedirect == isRedirect)&&(identical(other.redirectUrl, redirectUrl) || other.redirectUrl == redirectUrl)&&(identical(other.statusCode, statusCode) || other.statusCode == statusCode)&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,isRedirect,redirectUrl,statusCode,data);

@override
String toString() {
  return 'BankAccountLinkResponseModel(isRedirect: $isRedirect, redirectUrl: $redirectUrl, statusCode: $statusCode, data: $data)';
}


}

/// @nodoc
abstract mixin class _$BankAccountLinkResponseModelCopyWith<$Res> implements $BankAccountLinkResponseModelCopyWith<$Res> {
  factory _$BankAccountLinkResponseModelCopyWith(_BankAccountLinkResponseModel value, $Res Function(_BankAccountLinkResponseModel) _then) = __$BankAccountLinkResponseModelCopyWithImpl;
@override @useResult
$Res call({
 String? isRedirect, String? redirectUrl, String? statusCode, BankAccountLinkResponseDataModel? data
});


@override $BankAccountLinkResponseDataModelCopyWith<$Res>? get data;

}
/// @nodoc
class __$BankAccountLinkResponseModelCopyWithImpl<$Res>
    implements _$BankAccountLinkResponseModelCopyWith<$Res> {
  __$BankAccountLinkResponseModelCopyWithImpl(this._self, this._then);

  final _BankAccountLinkResponseModel _self;
  final $Res Function(_BankAccountLinkResponseModel) _then;

/// Create a copy of BankAccountLinkResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isRedirect = freezed,Object? redirectUrl = freezed,Object? statusCode = freezed,Object? data = freezed,}) {
  return _then(_BankAccountLinkResponseModel(
isRedirect: freezed == isRedirect ? _self.isRedirect : isRedirect // ignore: cast_nullable_to_non_nullable
as String?,redirectUrl: freezed == redirectUrl ? _self.redirectUrl : redirectUrl // ignore: cast_nullable_to_non_nullable
as String?,statusCode: freezed == statusCode ? _self.statusCode : statusCode // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as BankAccountLinkResponseDataModel?,
  ));
}

/// Create a copy of BankAccountLinkResponseModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BankAccountLinkResponseDataModelCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $BankAccountLinkResponseDataModelCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// @nodoc
mixin _$BankAccountLinkResponseDataModel {

 String? get backUrl; String? get linkUrlFail; String? get linkUrlSuccess;
/// Create a copy of BankAccountLinkResponseDataModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BankAccountLinkResponseDataModelCopyWith<BankAccountLinkResponseDataModel> get copyWith => _$BankAccountLinkResponseDataModelCopyWithImpl<BankAccountLinkResponseDataModel>(this as BankAccountLinkResponseDataModel, _$identity);

  /// Serializes this BankAccountLinkResponseDataModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BankAccountLinkResponseDataModel&&(identical(other.backUrl, backUrl) || other.backUrl == backUrl)&&(identical(other.linkUrlFail, linkUrlFail) || other.linkUrlFail == linkUrlFail)&&(identical(other.linkUrlSuccess, linkUrlSuccess) || other.linkUrlSuccess == linkUrlSuccess));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,backUrl,linkUrlFail,linkUrlSuccess);

@override
String toString() {
  return 'BankAccountLinkResponseDataModel(backUrl: $backUrl, linkUrlFail: $linkUrlFail, linkUrlSuccess: $linkUrlSuccess)';
}


}

/// @nodoc
abstract mixin class $BankAccountLinkResponseDataModelCopyWith<$Res>  {
  factory $BankAccountLinkResponseDataModelCopyWith(BankAccountLinkResponseDataModel value, $Res Function(BankAccountLinkResponseDataModel) _then) = _$BankAccountLinkResponseDataModelCopyWithImpl;
@useResult
$Res call({
 String? backUrl, String? linkUrlFail, String? linkUrlSuccess
});




}
/// @nodoc
class _$BankAccountLinkResponseDataModelCopyWithImpl<$Res>
    implements $BankAccountLinkResponseDataModelCopyWith<$Res> {
  _$BankAccountLinkResponseDataModelCopyWithImpl(this._self, this._then);

  final BankAccountLinkResponseDataModel _self;
  final $Res Function(BankAccountLinkResponseDataModel) _then;

/// Create a copy of BankAccountLinkResponseDataModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? backUrl = freezed,Object? linkUrlFail = freezed,Object? linkUrlSuccess = freezed,}) {
  return _then(_self.copyWith(
backUrl: freezed == backUrl ? _self.backUrl : backUrl // ignore: cast_nullable_to_non_nullable
as String?,linkUrlFail: freezed == linkUrlFail ? _self.linkUrlFail : linkUrlFail // ignore: cast_nullable_to_non_nullable
as String?,linkUrlSuccess: freezed == linkUrlSuccess ? _self.linkUrlSuccess : linkUrlSuccess // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BankAccountLinkResponseDataModel].
extension BankAccountLinkResponseDataModelPatterns on BankAccountLinkResponseDataModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BankAccountLinkResponseDataModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BankAccountLinkResponseDataModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BankAccountLinkResponseDataModel value)  $default,){
final _that = this;
switch (_that) {
case _BankAccountLinkResponseDataModel():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BankAccountLinkResponseDataModel value)?  $default,){
final _that = this;
switch (_that) {
case _BankAccountLinkResponseDataModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? backUrl,  String? linkUrlFail,  String? linkUrlSuccess)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BankAccountLinkResponseDataModel() when $default != null:
return $default(_that.backUrl,_that.linkUrlFail,_that.linkUrlSuccess);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? backUrl,  String? linkUrlFail,  String? linkUrlSuccess)  $default,) {final _that = this;
switch (_that) {
case _BankAccountLinkResponseDataModel():
return $default(_that.backUrl,_that.linkUrlFail,_that.linkUrlSuccess);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? backUrl,  String? linkUrlFail,  String? linkUrlSuccess)?  $default,) {final _that = this;
switch (_that) {
case _BankAccountLinkResponseDataModel() when $default != null:
return $default(_that.backUrl,_that.linkUrlFail,_that.linkUrlSuccess);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BankAccountLinkResponseDataModel implements BankAccountLinkResponseDataModel {
  const _BankAccountLinkResponseDataModel({this.backUrl, this.linkUrlFail, this.linkUrlSuccess});
  factory _BankAccountLinkResponseDataModel.fromJson(Map<String, dynamic> json) => _$BankAccountLinkResponseDataModelFromJson(json);

@override final  String? backUrl;
@override final  String? linkUrlFail;
@override final  String? linkUrlSuccess;

/// Create a copy of BankAccountLinkResponseDataModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BankAccountLinkResponseDataModelCopyWith<_BankAccountLinkResponseDataModel> get copyWith => __$BankAccountLinkResponseDataModelCopyWithImpl<_BankAccountLinkResponseDataModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BankAccountLinkResponseDataModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BankAccountLinkResponseDataModel&&(identical(other.backUrl, backUrl) || other.backUrl == backUrl)&&(identical(other.linkUrlFail, linkUrlFail) || other.linkUrlFail == linkUrlFail)&&(identical(other.linkUrlSuccess, linkUrlSuccess) || other.linkUrlSuccess == linkUrlSuccess));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,backUrl,linkUrlFail,linkUrlSuccess);

@override
String toString() {
  return 'BankAccountLinkResponseDataModel(backUrl: $backUrl, linkUrlFail: $linkUrlFail, linkUrlSuccess: $linkUrlSuccess)';
}


}

/// @nodoc
abstract mixin class _$BankAccountLinkResponseDataModelCopyWith<$Res> implements $BankAccountLinkResponseDataModelCopyWith<$Res> {
  factory _$BankAccountLinkResponseDataModelCopyWith(_BankAccountLinkResponseDataModel value, $Res Function(_BankAccountLinkResponseDataModel) _then) = __$BankAccountLinkResponseDataModelCopyWithImpl;
@override @useResult
$Res call({
 String? backUrl, String? linkUrlFail, String? linkUrlSuccess
});




}
/// @nodoc
class __$BankAccountLinkResponseDataModelCopyWithImpl<$Res>
    implements _$BankAccountLinkResponseDataModelCopyWith<$Res> {
  __$BankAccountLinkResponseDataModelCopyWithImpl(this._self, this._then);

  final _BankAccountLinkResponseDataModel _self;
  final $Res Function(_BankAccountLinkResponseDataModel) _then;

/// Create a copy of BankAccountLinkResponseDataModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? backUrl = freezed,Object? linkUrlFail = freezed,Object? linkUrlSuccess = freezed,}) {
  return _then(_BankAccountLinkResponseDataModel(
backUrl: freezed == backUrl ? _self.backUrl : backUrl // ignore: cast_nullable_to_non_nullable
as String?,linkUrlFail: freezed == linkUrlFail ? _self.linkUrlFail : linkUrlFail // ignore: cast_nullable_to_non_nullable
as String?,linkUrlSuccess: freezed == linkUrlSuccess ? _self.linkUrlSuccess : linkUrlSuccess // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

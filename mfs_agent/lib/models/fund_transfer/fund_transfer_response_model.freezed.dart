// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fund_transfer_response_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FundTransferResponseModel {

 String? get message; String? get transactionId; String? get statusCode;
/// Create a copy of FundTransferResponseModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FundTransferResponseModelCopyWith<FundTransferResponseModel> get copyWith => _$FundTransferResponseModelCopyWithImpl<FundTransferResponseModel>(this as FundTransferResponseModel, _$identity);

  /// Serializes this FundTransferResponseModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FundTransferResponseModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FundTransferResponseModel&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.transactionId, _this.transactionId) || other.transactionId == _this.transactionId)&&(identical(other.statusCode, _this.statusCode) || other.statusCode == _this.statusCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FundTransferResponseModel;
  return Object.hash(runtimeType,_this.message,_this.transactionId,_this.statusCode);
}

@override
String toString() {
  final _this = this as FundTransferResponseModel;
  return 'FundTransferResponseModel(message: ${_this.message}, transactionId: ${_this.transactionId}, statusCode: ${_this.statusCode})';
}


}

/// @nodoc
abstract mixin class $FundTransferResponseModelCopyWith<$Res>  {
  factory $FundTransferResponseModelCopyWith(FundTransferResponseModel value, $Res Function(FundTransferResponseModel) _then) = _$FundTransferResponseModelCopyWithImpl;
@useResult
$Res call({
 String? message, String? transactionId, String? statusCode
});




}
/// @nodoc
class _$FundTransferResponseModelCopyWithImpl<$Res>
    implements $FundTransferResponseModelCopyWith<$Res> {
  _$FundTransferResponseModelCopyWithImpl(this._self, this._then);

  final FundTransferResponseModel _self;
  final $Res Function(FundTransferResponseModel) _then;

/// Create a copy of FundTransferResponseModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,Object? transactionId = freezed,Object? statusCode = freezed,}) {
  return _then(FundTransferResponseModel(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,transactionId: freezed == transactionId ? _self.transactionId : transactionId // ignore: cast_nullable_to_non_nullable
as String?,statusCode: freezed == statusCode ? _self.statusCode : statusCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FundTransferResponseModel].
extension FundTransferResponseModelPatterns on FundTransferResponseModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FundTransferResponseModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FundTransferResponseModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FundTransferResponseModel value)  $default,){
final _that = this;
switch (_that) {
case _FundTransferResponseModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FundTransferResponseModel value)?  $default,){
final _that = this;
switch (_that) {
case _FundTransferResponseModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? message,  String? transactionId,  String? statusCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FundTransferResponseModel() when $default != null:
return $default(_that.message,_that.transactionId,_that.statusCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? message,  String? transactionId,  String? statusCode)  $default,) {final _that = this;
switch (_that) {
case _FundTransferResponseModel():
return $default(_that.message,_that.transactionId,_that.statusCode);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? message,  String? transactionId,  String? statusCode)?  $default,) {final _that = this;
switch (_that) {
case _FundTransferResponseModel() when $default != null:
return $default(_that.message,_that.transactionId,_that.statusCode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FundTransferResponseModel implements FundTransferResponseModel {
  const _FundTransferResponseModel({this.message, this.transactionId, this.statusCode});
  factory _FundTransferResponseModel.fromJson(Map<String, dynamic> json) => _$FundTransferResponseModelFromJson(json);

@override final  String? message;
@override final  String? transactionId;
@override final  String? statusCode;

/// Create a copy of FundTransferResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FundTransferResponseModelCopyWith<_FundTransferResponseModel> get copyWith => __$FundTransferResponseModelCopyWithImpl<_FundTransferResponseModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FundTransferResponseModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FundTransferResponseModel&&(identical(other.message, message) || other.message == message)&&(identical(other.transactionId, transactionId) || other.transactionId == transactionId)&&(identical(other.statusCode, statusCode) || other.statusCode == statusCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message,transactionId,statusCode);
}

@override
String toString() {
    return 'FundTransferResponseModel(message: $message, transactionId: $transactionId, statusCode: $statusCode)';
}


}

/// @nodoc
abstract mixin class _$FundTransferResponseModelCopyWith<$Res> implements $FundTransferResponseModelCopyWith<$Res> {
  factory _$FundTransferResponseModelCopyWith(_FundTransferResponseModel value, $Res Function(_FundTransferResponseModel) _then) = __$FundTransferResponseModelCopyWithImpl;
@override @useResult
$Res call({
 String? message, String? transactionId, String? statusCode
});




}
/// @nodoc
class __$FundTransferResponseModelCopyWithImpl<$Res>
    implements _$FundTransferResponseModelCopyWith<$Res> {
  __$FundTransferResponseModelCopyWithImpl(this._self, this._then);

  final _FundTransferResponseModel _self;
  final $Res Function(_FundTransferResponseModel) _then;

/// Create a copy of FundTransferResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,Object? transactionId = freezed,Object? statusCode = freezed,}) {
  return _then(_FundTransferResponseModel(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,transactionId: freezed == transactionId ? _self.transactionId : transactionId // ignore: cast_nullable_to_non_nullable
as String?,statusCode: freezed == statusCode ? _self.statusCode : statusCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

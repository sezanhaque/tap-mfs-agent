// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fund_transfer_charge_response_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FundTransferChargeResponseModel {

 double? get transactionFee;
/// Create a copy of FundTransferChargeResponseModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FundTransferChargeResponseModelCopyWith<FundTransferChargeResponseModel> get copyWith => _$FundTransferChargeResponseModelCopyWithImpl<FundTransferChargeResponseModel>(this as FundTransferChargeResponseModel, _$identity);

  /// Serializes this FundTransferChargeResponseModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FundTransferChargeResponseModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FundTransferChargeResponseModel&&(identical(other.transactionFee, _this.transactionFee) || other.transactionFee == _this.transactionFee));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FundTransferChargeResponseModel;
  return Object.hash(runtimeType,_this.transactionFee);
}

@override
String toString() {
  final _this = this as FundTransferChargeResponseModel;
  return 'FundTransferChargeResponseModel(transactionFee: ${_this.transactionFee})';
}


}

/// @nodoc
abstract mixin class $FundTransferChargeResponseModelCopyWith<$Res>  {
  factory $FundTransferChargeResponseModelCopyWith(FundTransferChargeResponseModel value, $Res Function(FundTransferChargeResponseModel) _then) = _$FundTransferChargeResponseModelCopyWithImpl;
@useResult
$Res call({
 double? transactionFee
});




}
/// @nodoc
class _$FundTransferChargeResponseModelCopyWithImpl<$Res>
    implements $FundTransferChargeResponseModelCopyWith<$Res> {
  _$FundTransferChargeResponseModelCopyWithImpl(this._self, this._then);

  final FundTransferChargeResponseModel _self;
  final $Res Function(FundTransferChargeResponseModel) _then;

/// Create a copy of FundTransferChargeResponseModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? transactionFee = freezed,}) {
  return _then(FundTransferChargeResponseModel(
transactionFee: freezed == transactionFee ? _self.transactionFee : transactionFee // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [FundTransferChargeResponseModel].
extension FundTransferChargeResponseModelPatterns on FundTransferChargeResponseModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FundTransferChargeResponseModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FundTransferChargeResponseModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FundTransferChargeResponseModel value)  $default,){
final _that = this;
switch (_that) {
case _FundTransferChargeResponseModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FundTransferChargeResponseModel value)?  $default,){
final _that = this;
switch (_that) {
case _FundTransferChargeResponseModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double? transactionFee)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FundTransferChargeResponseModel() when $default != null:
return $default(_that.transactionFee);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double? transactionFee)  $default,) {final _that = this;
switch (_that) {
case _FundTransferChargeResponseModel():
return $default(_that.transactionFee);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double? transactionFee)?  $default,) {final _that = this;
switch (_that) {
case _FundTransferChargeResponseModel() when $default != null:
return $default(_that.transactionFee);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FundTransferChargeResponseModel implements FundTransferChargeResponseModel {
  const _FundTransferChargeResponseModel({this.transactionFee});
  factory _FundTransferChargeResponseModel.fromJson(Map<String, dynamic> json) => _$FundTransferChargeResponseModelFromJson(json);

@override final  double? transactionFee;

/// Create a copy of FundTransferChargeResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FundTransferChargeResponseModelCopyWith<_FundTransferChargeResponseModel> get copyWith => __$FundTransferChargeResponseModelCopyWithImpl<_FundTransferChargeResponseModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FundTransferChargeResponseModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FundTransferChargeResponseModel&&(identical(other.transactionFee, transactionFee) || other.transactionFee == transactionFee));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,transactionFee);
}

@override
String toString() {
    return 'FundTransferChargeResponseModel(transactionFee: $transactionFee)';
}


}

/// @nodoc
abstract mixin class _$FundTransferChargeResponseModelCopyWith<$Res> implements $FundTransferChargeResponseModelCopyWith<$Res> {
  factory _$FundTransferChargeResponseModelCopyWith(_FundTransferChargeResponseModel value, $Res Function(_FundTransferChargeResponseModel) _then) = __$FundTransferChargeResponseModelCopyWithImpl;
@override @useResult
$Res call({
 double? transactionFee
});




}
/// @nodoc
class __$FundTransferChargeResponseModelCopyWithImpl<$Res>
    implements _$FundTransferChargeResponseModelCopyWith<$Res> {
  __$FundTransferChargeResponseModelCopyWithImpl(this._self, this._then);

  final _FundTransferChargeResponseModel _self;
  final $Res Function(_FundTransferChargeResponseModel) _then;

/// Create a copy of FundTransferChargeResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? transactionFee = freezed,}) {
  return _then(_FundTransferChargeResponseModel(
transactionFee: freezed == transactionFee ? _self.transactionFee : transactionFee // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on

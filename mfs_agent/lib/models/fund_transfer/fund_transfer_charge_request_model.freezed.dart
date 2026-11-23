// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fund_transfer_charge_request_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FundTransferChargeRequestModel {

 String get bankCode; String get walletNumber; String get amount;
/// Create a copy of FundTransferChargeRequestModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FundTransferChargeRequestModelCopyWith<FundTransferChargeRequestModel> get copyWith => _$FundTransferChargeRequestModelCopyWithImpl<FundTransferChargeRequestModel>(this as FundTransferChargeRequestModel, _$identity);

  /// Serializes this FundTransferChargeRequestModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FundTransferChargeRequestModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FundTransferChargeRequestModel&&(identical(other.bankCode, _this.bankCode) || other.bankCode == _this.bankCode)&&(identical(other.walletNumber, _this.walletNumber) || other.walletNumber == _this.walletNumber)&&(identical(other.amount, _this.amount) || other.amount == _this.amount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FundTransferChargeRequestModel;
  return Object.hash(runtimeType,_this.bankCode,_this.walletNumber,_this.amount);
}

@override
String toString() {
  final _this = this as FundTransferChargeRequestModel;
  return 'FundTransferChargeRequestModel(bankCode: ${_this.bankCode}, walletNumber: ${_this.walletNumber}, amount: ${_this.amount})';
}


}

/// @nodoc
abstract mixin class $FundTransferChargeRequestModelCopyWith<$Res>  {
  factory $FundTransferChargeRequestModelCopyWith(FundTransferChargeRequestModel value, $Res Function(FundTransferChargeRequestModel) _then) = _$FundTransferChargeRequestModelCopyWithImpl;
@useResult
$Res call({
 String bankCode, String walletNumber, String amount
});




}
/// @nodoc
class _$FundTransferChargeRequestModelCopyWithImpl<$Res>
    implements $FundTransferChargeRequestModelCopyWith<$Res> {
  _$FundTransferChargeRequestModelCopyWithImpl(this._self, this._then);

  final FundTransferChargeRequestModel _self;
  final $Res Function(FundTransferChargeRequestModel) _then;

/// Create a copy of FundTransferChargeRequestModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bankCode = null,Object? walletNumber = null,Object? amount = null,}) {
  return _then(FundTransferChargeRequestModel(
bankCode: null == bankCode ? _self.bankCode : bankCode // ignore: cast_nullable_to_non_nullable
as String,walletNumber: null == walletNumber ? _self.walletNumber : walletNumber // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FundTransferChargeRequestModel].
extension FundTransferChargeRequestModelPatterns on FundTransferChargeRequestModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FundTransferChargeRequestModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FundTransferChargeRequestModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FundTransferChargeRequestModel value)  $default,){
final _that = this;
switch (_that) {
case _FundTransferChargeRequestModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FundTransferChargeRequestModel value)?  $default,){
final _that = this;
switch (_that) {
case _FundTransferChargeRequestModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String bankCode,  String walletNumber,  String amount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FundTransferChargeRequestModel() when $default != null:
return $default(_that.bankCode,_that.walletNumber,_that.amount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String bankCode,  String walletNumber,  String amount)  $default,) {final _that = this;
switch (_that) {
case _FundTransferChargeRequestModel():
return $default(_that.bankCode,_that.walletNumber,_that.amount);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String bankCode,  String walletNumber,  String amount)?  $default,) {final _that = this;
switch (_that) {
case _FundTransferChargeRequestModel() when $default != null:
return $default(_that.bankCode,_that.walletNumber,_that.amount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FundTransferChargeRequestModel implements FundTransferChargeRequestModel {
  const _FundTransferChargeRequestModel({required this.bankCode, required this.walletNumber, required this.amount});
  factory _FundTransferChargeRequestModel.fromJson(Map<String, dynamic> json) => _$FundTransferChargeRequestModelFromJson(json);

@override final  String bankCode;
@override final  String walletNumber;
@override final  String amount;

/// Create a copy of FundTransferChargeRequestModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FundTransferChargeRequestModelCopyWith<_FundTransferChargeRequestModel> get copyWith => __$FundTransferChargeRequestModelCopyWithImpl<_FundTransferChargeRequestModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FundTransferChargeRequestModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FundTransferChargeRequestModel&&(identical(other.bankCode, bankCode) || other.bankCode == bankCode)&&(identical(other.walletNumber, walletNumber) || other.walletNumber == walletNumber)&&(identical(other.amount, amount) || other.amount == amount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,bankCode,walletNumber,amount);
}

@override
String toString() {
    return 'FundTransferChargeRequestModel(bankCode: $bankCode, walletNumber: $walletNumber, amount: $amount)';
}


}

/// @nodoc
abstract mixin class _$FundTransferChargeRequestModelCopyWith<$Res> implements $FundTransferChargeRequestModelCopyWith<$Res> {
  factory _$FundTransferChargeRequestModelCopyWith(_FundTransferChargeRequestModel value, $Res Function(_FundTransferChargeRequestModel) _then) = __$FundTransferChargeRequestModelCopyWithImpl;
@override @useResult
$Res call({
 String bankCode, String walletNumber, String amount
});




}
/// @nodoc
class __$FundTransferChargeRequestModelCopyWithImpl<$Res>
    implements _$FundTransferChargeRequestModelCopyWith<$Res> {
  __$FundTransferChargeRequestModelCopyWithImpl(this._self, this._then);

  final _FundTransferChargeRequestModel _self;
  final $Res Function(_FundTransferChargeRequestModel) _then;

/// Create a copy of FundTransferChargeRequestModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bankCode = null,Object? walletNumber = null,Object? amount = null,}) {
  return _then(_FundTransferChargeRequestModel(
bankCode: null == bankCode ? _self.bankCode : bankCode // ignore: cast_nullable_to_non_nullable
as String,walletNumber: null == walletNumber ? _self.walletNumber : walletNumber // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on

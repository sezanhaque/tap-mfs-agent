// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fund_transfer_request_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FundTransferRequestModel {

 String get accountName; String get accountNumber; bool get isSave; String get purpose; String get bankCode; String get pin; String get amount;
/// Create a copy of FundTransferRequestModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FundTransferRequestModelCopyWith<FundTransferRequestModel> get copyWith => _$FundTransferRequestModelCopyWithImpl<FundTransferRequestModel>(this as FundTransferRequestModel, _$identity);

  /// Serializes this FundTransferRequestModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FundTransferRequestModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FundTransferRequestModel&&(identical(other.accountName, _this.accountName) || other.accountName == _this.accountName)&&(identical(other.accountNumber, _this.accountNumber) || other.accountNumber == _this.accountNumber)&&(identical(other.isSave, _this.isSave) || other.isSave == _this.isSave)&&(identical(other.purpose, _this.purpose) || other.purpose == _this.purpose)&&(identical(other.bankCode, _this.bankCode) || other.bankCode == _this.bankCode)&&(identical(other.pin, _this.pin) || other.pin == _this.pin)&&(identical(other.amount, _this.amount) || other.amount == _this.amount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FundTransferRequestModel;
  return Object.hash(runtimeType,_this.accountName,_this.accountNumber,_this.isSave,_this.purpose,_this.bankCode,_this.pin,_this.amount);
}

@override
String toString() {
  final _this = this as FundTransferRequestModel;
  return 'FundTransferRequestModel(accountName: ${_this.accountName}, accountNumber: ${_this.accountNumber}, isSave: ${_this.isSave}, purpose: ${_this.purpose}, bankCode: ${_this.bankCode}, pin: ${_this.pin}, amount: ${_this.amount})';
}


}

/// @nodoc
abstract mixin class $FundTransferRequestModelCopyWith<$Res>  {
  factory $FundTransferRequestModelCopyWith(FundTransferRequestModel value, $Res Function(FundTransferRequestModel) _then) = _$FundTransferRequestModelCopyWithImpl;
@useResult
$Res call({
 String accountName, String accountNumber, bool isSave, String purpose, String bankCode, String pin, String amount
});




}
/// @nodoc
class _$FundTransferRequestModelCopyWithImpl<$Res>
    implements $FundTransferRequestModelCopyWith<$Res> {
  _$FundTransferRequestModelCopyWithImpl(this._self, this._then);

  final FundTransferRequestModel _self;
  final $Res Function(FundTransferRequestModel) _then;

/// Create a copy of FundTransferRequestModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accountName = null,Object? accountNumber = null,Object? isSave = null,Object? purpose = null,Object? bankCode = null,Object? pin = null,Object? amount = null,}) {
  return _then(FundTransferRequestModel(
accountName: null == accountName ? _self.accountName : accountName // ignore: cast_nullable_to_non_nullable
as String,accountNumber: null == accountNumber ? _self.accountNumber : accountNumber // ignore: cast_nullable_to_non_nullable
as String,isSave: null == isSave ? _self.isSave : isSave // ignore: cast_nullable_to_non_nullable
as bool,purpose: null == purpose ? _self.purpose : purpose // ignore: cast_nullable_to_non_nullable
as String,bankCode: null == bankCode ? _self.bankCode : bankCode // ignore: cast_nullable_to_non_nullable
as String,pin: null == pin ? _self.pin : pin // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FundTransferRequestModel].
extension FundTransferRequestModelPatterns on FundTransferRequestModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FundTransferRequestModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FundTransferRequestModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FundTransferRequestModel value)  $default,){
final _that = this;
switch (_that) {
case _FundTransferRequestModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FundTransferRequestModel value)?  $default,){
final _that = this;
switch (_that) {
case _FundTransferRequestModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String accountName,  String accountNumber,  bool isSave,  String purpose,  String bankCode,  String pin,  String amount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FundTransferRequestModel() when $default != null:
return $default(_that.accountName,_that.accountNumber,_that.isSave,_that.purpose,_that.bankCode,_that.pin,_that.amount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String accountName,  String accountNumber,  bool isSave,  String purpose,  String bankCode,  String pin,  String amount)  $default,) {final _that = this;
switch (_that) {
case _FundTransferRequestModel():
return $default(_that.accountName,_that.accountNumber,_that.isSave,_that.purpose,_that.bankCode,_that.pin,_that.amount);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String accountName,  String accountNumber,  bool isSave,  String purpose,  String bankCode,  String pin,  String amount)?  $default,) {final _that = this;
switch (_that) {
case _FundTransferRequestModel() when $default != null:
return $default(_that.accountName,_that.accountNumber,_that.isSave,_that.purpose,_that.bankCode,_that.pin,_that.amount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FundTransferRequestModel implements FundTransferRequestModel {
  const _FundTransferRequestModel({required this.accountName, required this.accountNumber, required this.isSave, required this.purpose, required this.bankCode, required this.pin, required this.amount});
  factory _FundTransferRequestModel.fromJson(Map<String, dynamic> json) => _$FundTransferRequestModelFromJson(json);

@override final  String accountName;
@override final  String accountNumber;
@override final  bool isSave;
@override final  String purpose;
@override final  String bankCode;
@override final  String pin;
@override final  String amount;

/// Create a copy of FundTransferRequestModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FundTransferRequestModelCopyWith<_FundTransferRequestModel> get copyWith => __$FundTransferRequestModelCopyWithImpl<_FundTransferRequestModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FundTransferRequestModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FundTransferRequestModel&&(identical(other.accountName, accountName) || other.accountName == accountName)&&(identical(other.accountNumber, accountNumber) || other.accountNumber == accountNumber)&&(identical(other.isSave, isSave) || other.isSave == isSave)&&(identical(other.purpose, purpose) || other.purpose == purpose)&&(identical(other.bankCode, bankCode) || other.bankCode == bankCode)&&(identical(other.pin, pin) || other.pin == pin)&&(identical(other.amount, amount) || other.amount == amount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,accountName,accountNumber,isSave,purpose,bankCode,pin,amount);
}

@override
String toString() {
    return 'FundTransferRequestModel(accountName: $accountName, accountNumber: $accountNumber, isSave: $isSave, purpose: $purpose, bankCode: $bankCode, pin: $pin, amount: $amount)';
}


}

/// @nodoc
abstract mixin class _$FundTransferRequestModelCopyWith<$Res> implements $FundTransferRequestModelCopyWith<$Res> {
  factory _$FundTransferRequestModelCopyWith(_FundTransferRequestModel value, $Res Function(_FundTransferRequestModel) _then) = __$FundTransferRequestModelCopyWithImpl;
@override @useResult
$Res call({
 String accountName, String accountNumber, bool isSave, String purpose, String bankCode, String pin, String amount
});




}
/// @nodoc
class __$FundTransferRequestModelCopyWithImpl<$Res>
    implements _$FundTransferRequestModelCopyWith<$Res> {
  __$FundTransferRequestModelCopyWithImpl(this._self, this._then);

  final _FundTransferRequestModel _self;
  final $Res Function(_FundTransferRequestModel) _then;

/// Create a copy of FundTransferRequestModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accountName = null,Object? accountNumber = null,Object? isSave = null,Object? purpose = null,Object? bankCode = null,Object? pin = null,Object? amount = null,}) {
  return _then(_FundTransferRequestModel(
accountName: null == accountName ? _self.accountName : accountName // ignore: cast_nullable_to_non_nullable
as String,accountNumber: null == accountNumber ? _self.accountNumber : accountNumber // ignore: cast_nullable_to_non_nullable
as String,isSave: null == isSave ? _self.isSave : isSave // ignore: cast_nullable_to_non_nullable
as bool,purpose: null == purpose ? _self.purpose : purpose // ignore: cast_nullable_to_non_nullable
as String,bankCode: null == bankCode ? _self.bankCode : bankCode // ignore: cast_nullable_to_non_nullable
as String,pin: null == pin ? _self.pin : pin // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on

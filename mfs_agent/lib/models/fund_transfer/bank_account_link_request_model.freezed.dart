// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bank_account_link_request_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BankAccountLinkRequestModel {

 String get accountName; String get accountNumber; String get bankCode;
/// Create a copy of BankAccountLinkRequestModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BankAccountLinkRequestModelCopyWith<BankAccountLinkRequestModel> get copyWith => _$BankAccountLinkRequestModelCopyWithImpl<BankAccountLinkRequestModel>(this as BankAccountLinkRequestModel, _$identity);

  /// Serializes this BankAccountLinkRequestModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BankAccountLinkRequestModel&&(identical(other.accountName, accountName) || other.accountName == accountName)&&(identical(other.accountNumber, accountNumber) || other.accountNumber == accountNumber)&&(identical(other.bankCode, bankCode) || other.bankCode == bankCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,accountName,accountNumber,bankCode);

@override
String toString() {
  return 'BankAccountLinkRequestModel(accountName: $accountName, accountNumber: $accountNumber, bankCode: $bankCode)';
}


}

/// @nodoc
abstract mixin class $BankAccountLinkRequestModelCopyWith<$Res>  {
  factory $BankAccountLinkRequestModelCopyWith(BankAccountLinkRequestModel value, $Res Function(BankAccountLinkRequestModel) _then) = _$BankAccountLinkRequestModelCopyWithImpl;
@useResult
$Res call({
 String accountName, String accountNumber, String bankCode
});




}
/// @nodoc
class _$BankAccountLinkRequestModelCopyWithImpl<$Res>
    implements $BankAccountLinkRequestModelCopyWith<$Res> {
  _$BankAccountLinkRequestModelCopyWithImpl(this._self, this._then);

  final BankAccountLinkRequestModel _self;
  final $Res Function(BankAccountLinkRequestModel) _then;

/// Create a copy of BankAccountLinkRequestModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accountName = null,Object? accountNumber = null,Object? bankCode = null,}) {
  return _then(_self.copyWith(
accountName: null == accountName ? _self.accountName : accountName // ignore: cast_nullable_to_non_nullable
as String,accountNumber: null == accountNumber ? _self.accountNumber : accountNumber // ignore: cast_nullable_to_non_nullable
as String,bankCode: null == bankCode ? _self.bankCode : bankCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [BankAccountLinkRequestModel].
extension BankAccountLinkRequestModelPatterns on BankAccountLinkRequestModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BankAccountLinkRequestModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BankAccountLinkRequestModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BankAccountLinkRequestModel value)  $default,){
final _that = this;
switch (_that) {
case _BankAccountLinkRequestModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BankAccountLinkRequestModel value)?  $default,){
final _that = this;
switch (_that) {
case _BankAccountLinkRequestModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String accountName,  String accountNumber,  String bankCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BankAccountLinkRequestModel() when $default != null:
return $default(_that.accountName,_that.accountNumber,_that.bankCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String accountName,  String accountNumber,  String bankCode)  $default,) {final _that = this;
switch (_that) {
case _BankAccountLinkRequestModel():
return $default(_that.accountName,_that.accountNumber,_that.bankCode);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String accountName,  String accountNumber,  String bankCode)?  $default,) {final _that = this;
switch (_that) {
case _BankAccountLinkRequestModel() when $default != null:
return $default(_that.accountName,_that.accountNumber,_that.bankCode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BankAccountLinkRequestModel implements BankAccountLinkRequestModel {
  const _BankAccountLinkRequestModel({required this.accountName, required this.accountNumber, required this.bankCode});
  factory _BankAccountLinkRequestModel.fromJson(Map<String, dynamic> json) => _$BankAccountLinkRequestModelFromJson(json);

@override final  String accountName;
@override final  String accountNumber;
@override final  String bankCode;

/// Create a copy of BankAccountLinkRequestModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BankAccountLinkRequestModelCopyWith<_BankAccountLinkRequestModel> get copyWith => __$BankAccountLinkRequestModelCopyWithImpl<_BankAccountLinkRequestModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BankAccountLinkRequestModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BankAccountLinkRequestModel&&(identical(other.accountName, accountName) || other.accountName == accountName)&&(identical(other.accountNumber, accountNumber) || other.accountNumber == accountNumber)&&(identical(other.bankCode, bankCode) || other.bankCode == bankCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,accountName,accountNumber,bankCode);

@override
String toString() {
  return 'BankAccountLinkRequestModel(accountName: $accountName, accountNumber: $accountNumber, bankCode: $bankCode)';
}


}

/// @nodoc
abstract mixin class _$BankAccountLinkRequestModelCopyWith<$Res> implements $BankAccountLinkRequestModelCopyWith<$Res> {
  factory _$BankAccountLinkRequestModelCopyWith(_BankAccountLinkRequestModel value, $Res Function(_BankAccountLinkRequestModel) _then) = __$BankAccountLinkRequestModelCopyWithImpl;
@override @useResult
$Res call({
 String accountName, String accountNumber, String bankCode
});




}
/// @nodoc
class __$BankAccountLinkRequestModelCopyWithImpl<$Res>
    implements _$BankAccountLinkRequestModelCopyWith<$Res> {
  __$BankAccountLinkRequestModelCopyWithImpl(this._self, this._then);

  final _BankAccountLinkRequestModel _self;
  final $Res Function(_BankAccountLinkRequestModel) _then;

/// Create a copy of BankAccountLinkRequestModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accountName = null,Object? accountNumber = null,Object? bankCode = null,}) {
  return _then(_BankAccountLinkRequestModel(
accountName: null == accountName ? _self.accountName : accountName // ignore: cast_nullable_to_non_nullable
as String,accountNumber: null == accountNumber ? _self.accountNumber : accountNumber // ignore: cast_nullable_to_non_nullable
as String,bankCode: null == bankCode ? _self.bankCode : bankCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on

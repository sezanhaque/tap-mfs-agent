// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bank_account_response_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BankAccountResponseModel {

 String? get accountName; String? get accountNumber; String? get bankCode; String? get token; String? get status; String? get remark;
/// Create a copy of BankAccountResponseModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BankAccountResponseModelCopyWith<BankAccountResponseModel> get copyWith => _$BankAccountResponseModelCopyWithImpl<BankAccountResponseModel>(this as BankAccountResponseModel, _$identity);

  /// Serializes this BankAccountResponseModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BankAccountResponseModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BankAccountResponseModel&&(identical(other.accountName, _this.accountName) || other.accountName == _this.accountName)&&(identical(other.accountNumber, _this.accountNumber) || other.accountNumber == _this.accountNumber)&&(identical(other.bankCode, _this.bankCode) || other.bankCode == _this.bankCode)&&(identical(other.token, _this.token) || other.token == _this.token)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.remark, _this.remark) || other.remark == _this.remark));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BankAccountResponseModel;
  return Object.hash(runtimeType,_this.accountName,_this.accountNumber,_this.bankCode,_this.token,_this.status,_this.remark);
}

@override
String toString() {
  final _this = this as BankAccountResponseModel;
  return 'BankAccountResponseModel(accountName: ${_this.accountName}, accountNumber: ${_this.accountNumber}, bankCode: ${_this.bankCode}, token: ${_this.token}, status: ${_this.status}, remark: ${_this.remark})';
}


}

/// @nodoc
abstract mixin class $BankAccountResponseModelCopyWith<$Res>  {
  factory $BankAccountResponseModelCopyWith(BankAccountResponseModel value, $Res Function(BankAccountResponseModel) _then) = _$BankAccountResponseModelCopyWithImpl;
@useResult
$Res call({
 String? accountName, String? accountNumber, String? bankCode, String? token, String? status, String? remark
});




}
/// @nodoc
class _$BankAccountResponseModelCopyWithImpl<$Res>
    implements $BankAccountResponseModelCopyWith<$Res> {
  _$BankAccountResponseModelCopyWithImpl(this._self, this._then);

  final BankAccountResponseModel _self;
  final $Res Function(BankAccountResponseModel) _then;

/// Create a copy of BankAccountResponseModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accountName = freezed,Object? accountNumber = freezed,Object? bankCode = freezed,Object? token = freezed,Object? status = freezed,Object? remark = freezed,}) {
  return _then(BankAccountResponseModel(
accountName: freezed == accountName ? _self.accountName : accountName // ignore: cast_nullable_to_non_nullable
as String?,accountNumber: freezed == accountNumber ? _self.accountNumber : accountNumber // ignore: cast_nullable_to_non_nullable
as String?,bankCode: freezed == bankCode ? _self.bankCode : bankCode // ignore: cast_nullable_to_non_nullable
as String?,token: freezed == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,remark: freezed == remark ? _self.remark : remark // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BankAccountResponseModel].
extension BankAccountResponseModelPatterns on BankAccountResponseModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BankAccountResponseModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BankAccountResponseModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BankAccountResponseModel value)  $default,){
final _that = this;
switch (_that) {
case _BankAccountResponseModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BankAccountResponseModel value)?  $default,){
final _that = this;
switch (_that) {
case _BankAccountResponseModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? accountName,  String? accountNumber,  String? bankCode,  String? token,  String? status,  String? remark)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BankAccountResponseModel() when $default != null:
return $default(_that.accountName,_that.accountNumber,_that.bankCode,_that.token,_that.status,_that.remark);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? accountName,  String? accountNumber,  String? bankCode,  String? token,  String? status,  String? remark)  $default,) {final _that = this;
switch (_that) {
case _BankAccountResponseModel():
return $default(_that.accountName,_that.accountNumber,_that.bankCode,_that.token,_that.status,_that.remark);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? accountName,  String? accountNumber,  String? bankCode,  String? token,  String? status,  String? remark)?  $default,) {final _that = this;
switch (_that) {
case _BankAccountResponseModel() when $default != null:
return $default(_that.accountName,_that.accountNumber,_that.bankCode,_that.token,_that.status,_that.remark);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BankAccountResponseModel implements BankAccountResponseModel {
  const _BankAccountResponseModel({this.accountName, this.accountNumber, this.bankCode, this.token, this.status, this.remark});
  factory _BankAccountResponseModel.fromJson(Map<String, dynamic> json) => _$BankAccountResponseModelFromJson(json);

@override final  String? accountName;
@override final  String? accountNumber;
@override final  String? bankCode;
@override final  String? token;
@override final  String? status;
@override final  String? remark;

/// Create a copy of BankAccountResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BankAccountResponseModelCopyWith<_BankAccountResponseModel> get copyWith => __$BankAccountResponseModelCopyWithImpl<_BankAccountResponseModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BankAccountResponseModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BankAccountResponseModel&&(identical(other.accountName, accountName) || other.accountName == accountName)&&(identical(other.accountNumber, accountNumber) || other.accountNumber == accountNumber)&&(identical(other.bankCode, bankCode) || other.bankCode == bankCode)&&(identical(other.token, token) || other.token == token)&&(identical(other.status, status) || other.status == status)&&(identical(other.remark, remark) || other.remark == remark));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,accountName,accountNumber,bankCode,token,status,remark);
}

@override
String toString() {
    return 'BankAccountResponseModel(accountName: $accountName, accountNumber: $accountNumber, bankCode: $bankCode, token: $token, status: $status, remark: $remark)';
}


}

/// @nodoc
abstract mixin class _$BankAccountResponseModelCopyWith<$Res> implements $BankAccountResponseModelCopyWith<$Res> {
  factory _$BankAccountResponseModelCopyWith(_BankAccountResponseModel value, $Res Function(_BankAccountResponseModel) _then) = __$BankAccountResponseModelCopyWithImpl;
@override @useResult
$Res call({
 String? accountName, String? accountNumber, String? bankCode, String? token, String? status, String? remark
});




}
/// @nodoc
class __$BankAccountResponseModelCopyWithImpl<$Res>
    implements _$BankAccountResponseModelCopyWith<$Res> {
  __$BankAccountResponseModelCopyWithImpl(this._self, this._then);

  final _BankAccountResponseModel _self;
  final $Res Function(_BankAccountResponseModel) _then;

/// Create a copy of BankAccountResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accountName = freezed,Object? accountNumber = freezed,Object? bankCode = freezed,Object? token = freezed,Object? status = freezed,Object? remark = freezed,}) {
  return _then(_BankAccountResponseModel(
accountName: freezed == accountName ? _self.accountName : accountName // ignore: cast_nullable_to_non_nullable
as String?,accountNumber: freezed == accountNumber ? _self.accountNumber : accountNumber // ignore: cast_nullable_to_non_nullable
as String?,bankCode: freezed == bankCode ? _self.bankCode : bankCode // ignore: cast_nullable_to_non_nullable
as String?,token: freezed == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,remark: freezed == remark ? _self.remark : remark // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

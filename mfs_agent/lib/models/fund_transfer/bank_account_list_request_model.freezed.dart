// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bank_account_list_request_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BankAccountListRequestModel {

 String get bankCode; int get linkedAccountListType;
/// Create a copy of BankAccountListRequestModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BankAccountListRequestModelCopyWith<BankAccountListRequestModel> get copyWith => _$BankAccountListRequestModelCopyWithImpl<BankAccountListRequestModel>(this as BankAccountListRequestModel, _$identity);

  /// Serializes this BankAccountListRequestModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BankAccountListRequestModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BankAccountListRequestModel&&(identical(other.bankCode, _this.bankCode) || other.bankCode == _this.bankCode)&&(identical(other.linkedAccountListType, _this.linkedAccountListType) || other.linkedAccountListType == _this.linkedAccountListType));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BankAccountListRequestModel;
  return Object.hash(runtimeType,_this.bankCode,_this.linkedAccountListType);
}

@override
String toString() {
  final _this = this as BankAccountListRequestModel;
  return 'BankAccountListRequestModel(bankCode: ${_this.bankCode}, linkedAccountListType: ${_this.linkedAccountListType})';
}


}

/// @nodoc
abstract mixin class $BankAccountListRequestModelCopyWith<$Res>  {
  factory $BankAccountListRequestModelCopyWith(BankAccountListRequestModel value, $Res Function(BankAccountListRequestModel) _then) = _$BankAccountListRequestModelCopyWithImpl;
@useResult
$Res call({
 String bankCode, int linkedAccountListType
});




}
/// @nodoc
class _$BankAccountListRequestModelCopyWithImpl<$Res>
    implements $BankAccountListRequestModelCopyWith<$Res> {
  _$BankAccountListRequestModelCopyWithImpl(this._self, this._then);

  final BankAccountListRequestModel _self;
  final $Res Function(BankAccountListRequestModel) _then;

/// Create a copy of BankAccountListRequestModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bankCode = null,Object? linkedAccountListType = null,}) {
  return _then(BankAccountListRequestModel(
bankCode: null == bankCode ? _self.bankCode : bankCode // ignore: cast_nullable_to_non_nullable
as String,linkedAccountListType: null == linkedAccountListType ? _self.linkedAccountListType : linkedAccountListType // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [BankAccountListRequestModel].
extension BankAccountListRequestModelPatterns on BankAccountListRequestModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BankAccountListRequestModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BankAccountListRequestModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BankAccountListRequestModel value)  $default,){
final _that = this;
switch (_that) {
case _BankAccountListRequestModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BankAccountListRequestModel value)?  $default,){
final _that = this;
switch (_that) {
case _BankAccountListRequestModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String bankCode,  int linkedAccountListType)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BankAccountListRequestModel() when $default != null:
return $default(_that.bankCode,_that.linkedAccountListType);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String bankCode,  int linkedAccountListType)  $default,) {final _that = this;
switch (_that) {
case _BankAccountListRequestModel():
return $default(_that.bankCode,_that.linkedAccountListType);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String bankCode,  int linkedAccountListType)?  $default,) {final _that = this;
switch (_that) {
case _BankAccountListRequestModel() when $default != null:
return $default(_that.bankCode,_that.linkedAccountListType);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BankAccountListRequestModel implements BankAccountListRequestModel {
  const _BankAccountListRequestModel({required this.bankCode, required this.linkedAccountListType});
  factory _BankAccountListRequestModel.fromJson(Map<String, dynamic> json) => _$BankAccountListRequestModelFromJson(json);

@override final  String bankCode;
@override final  int linkedAccountListType;

/// Create a copy of BankAccountListRequestModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BankAccountListRequestModelCopyWith<_BankAccountListRequestModel> get copyWith => __$BankAccountListRequestModelCopyWithImpl<_BankAccountListRequestModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BankAccountListRequestModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BankAccountListRequestModel&&(identical(other.bankCode, bankCode) || other.bankCode == bankCode)&&(identical(other.linkedAccountListType, linkedAccountListType) || other.linkedAccountListType == linkedAccountListType));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,bankCode,linkedAccountListType);
}

@override
String toString() {
    return 'BankAccountListRequestModel(bankCode: $bankCode, linkedAccountListType: $linkedAccountListType)';
}


}

/// @nodoc
abstract mixin class _$BankAccountListRequestModelCopyWith<$Res> implements $BankAccountListRequestModelCopyWith<$Res> {
  factory _$BankAccountListRequestModelCopyWith(_BankAccountListRequestModel value, $Res Function(_BankAccountListRequestModel) _then) = __$BankAccountListRequestModelCopyWithImpl;
@override @useResult
$Res call({
 String bankCode, int linkedAccountListType
});




}
/// @nodoc
class __$BankAccountListRequestModelCopyWithImpl<$Res>
    implements _$BankAccountListRequestModelCopyWith<$Res> {
  __$BankAccountListRequestModelCopyWithImpl(this._self, this._then);

  final _BankAccountListRequestModel _self;
  final $Res Function(_BankAccountListRequestModel) _then;

/// Create a copy of BankAccountListRequestModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bankCode = null,Object? linkedAccountListType = null,}) {
  return _then(_BankAccountListRequestModel(
bankCode: null == bankCode ? _self.bankCode : bankCode // ignore: cast_nullable_to_non_nullable
as String,linkedAccountListType: null == linkedAccountListType ? _self.linkedAccountListType : linkedAccountListType // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on

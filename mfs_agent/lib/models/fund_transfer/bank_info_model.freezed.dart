// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bank_info_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BankInfoModel {

 String get bankCode; String get bankName; String get bankShortName; String get logo;@JsonKey(unknownEnumValue: AccountType.unknown) AccountType get accountType; bool get addMoneyVisibility; bool get transferMoneyVisibility; bool get addMoneyLinkRequired; bool get transferMoneyLinkRequired; bool get directConnect;
/// Create a copy of BankInfoModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BankInfoModelCopyWith<BankInfoModel> get copyWith => _$BankInfoModelCopyWithImpl<BankInfoModel>(this as BankInfoModel, _$identity);

  /// Serializes this BankInfoModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BankInfoModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BankInfoModel&&(identical(other.bankCode, _this.bankCode) || other.bankCode == _this.bankCode)&&(identical(other.bankName, _this.bankName) || other.bankName == _this.bankName)&&(identical(other.bankShortName, _this.bankShortName) || other.bankShortName == _this.bankShortName)&&(identical(other.logo, _this.logo) || other.logo == _this.logo)&&(identical(other.accountType, _this.accountType) || other.accountType == _this.accountType)&&(identical(other.addMoneyVisibility, _this.addMoneyVisibility) || other.addMoneyVisibility == _this.addMoneyVisibility)&&(identical(other.transferMoneyVisibility, _this.transferMoneyVisibility) || other.transferMoneyVisibility == _this.transferMoneyVisibility)&&(identical(other.addMoneyLinkRequired, _this.addMoneyLinkRequired) || other.addMoneyLinkRequired == _this.addMoneyLinkRequired)&&(identical(other.transferMoneyLinkRequired, _this.transferMoneyLinkRequired) || other.transferMoneyLinkRequired == _this.transferMoneyLinkRequired)&&(identical(other.directConnect, _this.directConnect) || other.directConnect == _this.directConnect));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BankInfoModel;
  return Object.hash(runtimeType,_this.bankCode,_this.bankName,_this.bankShortName,_this.logo,_this.accountType,_this.addMoneyVisibility,_this.transferMoneyVisibility,_this.addMoneyLinkRequired,_this.transferMoneyLinkRequired,_this.directConnect);
}

@override
String toString() {
  final _this = this as BankInfoModel;
  return 'BankInfoModel(bankCode: ${_this.bankCode}, bankName: ${_this.bankName}, bankShortName: ${_this.bankShortName}, logo: ${_this.logo}, accountType: ${_this.accountType}, addMoneyVisibility: ${_this.addMoneyVisibility}, transferMoneyVisibility: ${_this.transferMoneyVisibility}, addMoneyLinkRequired: ${_this.addMoneyLinkRequired}, transferMoneyLinkRequired: ${_this.transferMoneyLinkRequired}, directConnect: ${_this.directConnect})';
}


}

/// @nodoc
abstract mixin class $BankInfoModelCopyWith<$Res>  {
  factory $BankInfoModelCopyWith(BankInfoModel value, $Res Function(BankInfoModel) _then) = _$BankInfoModelCopyWithImpl;
@useResult
$Res call({
 String bankCode, String bankName, String bankShortName, String logo,@JsonKey(unknownEnumValue: AccountType.unknown) AccountType accountType, bool addMoneyVisibility, bool transferMoneyVisibility, bool addMoneyLinkRequired, bool transferMoneyLinkRequired, bool directConnect
});




}
/// @nodoc
class _$BankInfoModelCopyWithImpl<$Res>
    implements $BankInfoModelCopyWith<$Res> {
  _$BankInfoModelCopyWithImpl(this._self, this._then);

  final BankInfoModel _self;
  final $Res Function(BankInfoModel) _then;

/// Create a copy of BankInfoModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bankCode = null,Object? bankName = null,Object? bankShortName = null,Object? logo = null,Object? accountType = null,Object? addMoneyVisibility = null,Object? transferMoneyVisibility = null,Object? addMoneyLinkRequired = null,Object? transferMoneyLinkRequired = null,Object? directConnect = null,}) {
  return _then(BankInfoModel(
bankCode: null == bankCode ? _self.bankCode : bankCode // ignore: cast_nullable_to_non_nullable
as String,bankName: null == bankName ? _self.bankName : bankName // ignore: cast_nullable_to_non_nullable
as String,bankShortName: null == bankShortName ? _self.bankShortName : bankShortName // ignore: cast_nullable_to_non_nullable
as String,logo: null == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as String,accountType: null == accountType ? _self.accountType : accountType // ignore: cast_nullable_to_non_nullable
as AccountType,addMoneyVisibility: null == addMoneyVisibility ? _self.addMoneyVisibility : addMoneyVisibility // ignore: cast_nullable_to_non_nullable
as bool,transferMoneyVisibility: null == transferMoneyVisibility ? _self.transferMoneyVisibility : transferMoneyVisibility // ignore: cast_nullable_to_non_nullable
as bool,addMoneyLinkRequired: null == addMoneyLinkRequired ? _self.addMoneyLinkRequired : addMoneyLinkRequired // ignore: cast_nullable_to_non_nullable
as bool,transferMoneyLinkRequired: null == transferMoneyLinkRequired ? _self.transferMoneyLinkRequired : transferMoneyLinkRequired // ignore: cast_nullable_to_non_nullable
as bool,directConnect: null == directConnect ? _self.directConnect : directConnect // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [BankInfoModel].
extension BankInfoModelPatterns on BankInfoModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BankInfoModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BankInfoModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BankInfoModel value)  $default,){
final _that = this;
switch (_that) {
case _BankInfoModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BankInfoModel value)?  $default,){
final _that = this;
switch (_that) {
case _BankInfoModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String bankCode,  String bankName,  String bankShortName,  String logo, @JsonKey(unknownEnumValue: AccountType.unknown)  AccountType accountType,  bool addMoneyVisibility,  bool transferMoneyVisibility,  bool addMoneyLinkRequired,  bool transferMoneyLinkRequired,  bool directConnect)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BankInfoModel() when $default != null:
return $default(_that.bankCode,_that.bankName,_that.bankShortName,_that.logo,_that.accountType,_that.addMoneyVisibility,_that.transferMoneyVisibility,_that.addMoneyLinkRequired,_that.transferMoneyLinkRequired,_that.directConnect);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String bankCode,  String bankName,  String bankShortName,  String logo, @JsonKey(unknownEnumValue: AccountType.unknown)  AccountType accountType,  bool addMoneyVisibility,  bool transferMoneyVisibility,  bool addMoneyLinkRequired,  bool transferMoneyLinkRequired,  bool directConnect)  $default,) {final _that = this;
switch (_that) {
case _BankInfoModel():
return $default(_that.bankCode,_that.bankName,_that.bankShortName,_that.logo,_that.accountType,_that.addMoneyVisibility,_that.transferMoneyVisibility,_that.addMoneyLinkRequired,_that.transferMoneyLinkRequired,_that.directConnect);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String bankCode,  String bankName,  String bankShortName,  String logo, @JsonKey(unknownEnumValue: AccountType.unknown)  AccountType accountType,  bool addMoneyVisibility,  bool transferMoneyVisibility,  bool addMoneyLinkRequired,  bool transferMoneyLinkRequired,  bool directConnect)?  $default,) {final _that = this;
switch (_that) {
case _BankInfoModel() when $default != null:
return $default(_that.bankCode,_that.bankName,_that.bankShortName,_that.logo,_that.accountType,_that.addMoneyVisibility,_that.transferMoneyVisibility,_that.addMoneyLinkRequired,_that.transferMoneyLinkRequired,_that.directConnect);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BankInfoModel implements BankInfoModel {
  const _BankInfoModel({required this.bankCode, required this.bankName, this.bankShortName = "", this.logo = "", @JsonKey(unknownEnumValue: AccountType.unknown) this.accountType = AccountType.unknown, this.addMoneyVisibility = false, this.transferMoneyVisibility = false, this.addMoneyLinkRequired = false, this.transferMoneyLinkRequired = false, this.directConnect = false});
  factory _BankInfoModel.fromJson(Map<String, dynamic> json) => _$BankInfoModelFromJson(json);

@override final  String bankCode;
@override final  String bankName;
@override@JsonKey() final  String bankShortName;
@override@JsonKey() final  String logo;
@override@JsonKey(unknownEnumValue: AccountType.unknown) final  AccountType accountType;
@override@JsonKey() final  bool addMoneyVisibility;
@override@JsonKey() final  bool transferMoneyVisibility;
@override@JsonKey() final  bool addMoneyLinkRequired;
@override@JsonKey() final  bool transferMoneyLinkRequired;
@override@JsonKey() final  bool directConnect;

/// Create a copy of BankInfoModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BankInfoModelCopyWith<_BankInfoModel> get copyWith => __$BankInfoModelCopyWithImpl<_BankInfoModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BankInfoModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BankInfoModel&&(identical(other.bankCode, bankCode) || other.bankCode == bankCode)&&(identical(other.bankName, bankName) || other.bankName == bankName)&&(identical(other.bankShortName, bankShortName) || other.bankShortName == bankShortName)&&(identical(other.logo, logo) || other.logo == logo)&&(identical(other.accountType, accountType) || other.accountType == accountType)&&(identical(other.addMoneyVisibility, addMoneyVisibility) || other.addMoneyVisibility == addMoneyVisibility)&&(identical(other.transferMoneyVisibility, transferMoneyVisibility) || other.transferMoneyVisibility == transferMoneyVisibility)&&(identical(other.addMoneyLinkRequired, addMoneyLinkRequired) || other.addMoneyLinkRequired == addMoneyLinkRequired)&&(identical(other.transferMoneyLinkRequired, transferMoneyLinkRequired) || other.transferMoneyLinkRequired == transferMoneyLinkRequired)&&(identical(other.directConnect, directConnect) || other.directConnect == directConnect));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,bankCode,bankName,bankShortName,logo,accountType,addMoneyVisibility,transferMoneyVisibility,addMoneyLinkRequired,transferMoneyLinkRequired,directConnect);
}

@override
String toString() {
    return 'BankInfoModel(bankCode: $bankCode, bankName: $bankName, bankShortName: $bankShortName, logo: $logo, accountType: $accountType, addMoneyVisibility: $addMoneyVisibility, transferMoneyVisibility: $transferMoneyVisibility, addMoneyLinkRequired: $addMoneyLinkRequired, transferMoneyLinkRequired: $transferMoneyLinkRequired, directConnect: $directConnect)';
}


}

/// @nodoc
abstract mixin class _$BankInfoModelCopyWith<$Res> implements $BankInfoModelCopyWith<$Res> {
  factory _$BankInfoModelCopyWith(_BankInfoModel value, $Res Function(_BankInfoModel) _then) = __$BankInfoModelCopyWithImpl;
@override @useResult
$Res call({
 String bankCode, String bankName, String bankShortName, String logo,@JsonKey(unknownEnumValue: AccountType.unknown) AccountType accountType, bool addMoneyVisibility, bool transferMoneyVisibility, bool addMoneyLinkRequired, bool transferMoneyLinkRequired, bool directConnect
});




}
/// @nodoc
class __$BankInfoModelCopyWithImpl<$Res>
    implements _$BankInfoModelCopyWith<$Res> {
  __$BankInfoModelCopyWithImpl(this._self, this._then);

  final _BankInfoModel _self;
  final $Res Function(_BankInfoModel) _then;

/// Create a copy of BankInfoModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bankCode = null,Object? bankName = null,Object? bankShortName = null,Object? logo = null,Object? accountType = null,Object? addMoneyVisibility = null,Object? transferMoneyVisibility = null,Object? addMoneyLinkRequired = null,Object? transferMoneyLinkRequired = null,Object? directConnect = null,}) {
  return _then(_BankInfoModel(
bankCode: null == bankCode ? _self.bankCode : bankCode // ignore: cast_nullable_to_non_nullable
as String,bankName: null == bankName ? _self.bankName : bankName // ignore: cast_nullable_to_non_nullable
as String,bankShortName: null == bankShortName ? _self.bankShortName : bankShortName // ignore: cast_nullable_to_non_nullable
as String,logo: null == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as String,accountType: null == accountType ? _self.accountType : accountType // ignore: cast_nullable_to_non_nullable
as AccountType,addMoneyVisibility: null == addMoneyVisibility ? _self.addMoneyVisibility : addMoneyVisibility // ignore: cast_nullable_to_non_nullable
as bool,transferMoneyVisibility: null == transferMoneyVisibility ? _self.transferMoneyVisibility : transferMoneyVisibility // ignore: cast_nullable_to_non_nullable
as bool,addMoneyLinkRequired: null == addMoneyLinkRequired ? _self.addMoneyLinkRequired : addMoneyLinkRequired // ignore: cast_nullable_to_non_nullable
as bool,transferMoneyLinkRequired: null == transferMoneyLinkRequired ? _self.transferMoneyLinkRequired : transferMoneyLinkRequired // ignore: cast_nullable_to_non_nullable
as bool,directConnect: null == directConnect ? _self.directConnect : directConnect // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on

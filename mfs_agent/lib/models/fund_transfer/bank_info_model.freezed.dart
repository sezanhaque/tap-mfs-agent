// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bank_info_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BankInfoModel {

@JsonKey(name: "bankCode") String get bankCode;@JsonKey(name: "bankName") String get bankName;@JsonKey(name: "bankShortName") String get bankShortName;@JsonKey(name: "logo") String get logo;@JsonKey(name: "accountType") AccountType get accountType;@JsonKey(name: "addMoneyVisibility") bool get addMoneyVisibility;@JsonKey(name: "transferMoneyVisibility") bool get transferMoneyVisibility;@JsonKey(name: "addMoneyLinkRequired") bool get addMoneyLinkRequired;@JsonKey(name: "transferMoneyLinkRequired") bool get transferMoneyLinkRequired;@JsonKey(name: "directConnect") bool get directConnect;
/// Create a copy of BankInfoModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BankInfoModelCopyWith<BankInfoModel> get copyWith => _$BankInfoModelCopyWithImpl<BankInfoModel>(this as BankInfoModel, _$identity);

  /// Serializes this BankInfoModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BankInfoModel&&(identical(other.bankCode, bankCode) || other.bankCode == bankCode)&&(identical(other.bankName, bankName) || other.bankName == bankName)&&(identical(other.bankShortName, bankShortName) || other.bankShortName == bankShortName)&&(identical(other.logo, logo) || other.logo == logo)&&(identical(other.accountType, accountType) || other.accountType == accountType)&&(identical(other.addMoneyVisibility, addMoneyVisibility) || other.addMoneyVisibility == addMoneyVisibility)&&(identical(other.transferMoneyVisibility, transferMoneyVisibility) || other.transferMoneyVisibility == transferMoneyVisibility)&&(identical(other.addMoneyLinkRequired, addMoneyLinkRequired) || other.addMoneyLinkRequired == addMoneyLinkRequired)&&(identical(other.transferMoneyLinkRequired, transferMoneyLinkRequired) || other.transferMoneyLinkRequired == transferMoneyLinkRequired)&&(identical(other.directConnect, directConnect) || other.directConnect == directConnect));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,bankCode,bankName,bankShortName,logo,accountType,addMoneyVisibility,transferMoneyVisibility,addMoneyLinkRequired,transferMoneyLinkRequired,directConnect);

@override
String toString() {
  return 'BankInfoModel(bankCode: $bankCode, bankName: $bankName, bankShortName: $bankShortName, logo: $logo, accountType: $accountType, addMoneyVisibility: $addMoneyVisibility, transferMoneyVisibility: $transferMoneyVisibility, addMoneyLinkRequired: $addMoneyLinkRequired, transferMoneyLinkRequired: $transferMoneyLinkRequired, directConnect: $directConnect)';
}


}

/// @nodoc
abstract mixin class $BankInfoModelCopyWith<$Res>  {
  factory $BankInfoModelCopyWith(BankInfoModel value, $Res Function(BankInfoModel) _then) = _$BankInfoModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "bankCode") String bankCode,@JsonKey(name: "bankName") String bankName,@JsonKey(name: "bankShortName") String bankShortName,@JsonKey(name: "logo") String logo,@JsonKey(name: "accountType") AccountType accountType,@JsonKey(name: "addMoneyVisibility") bool addMoneyVisibility,@JsonKey(name: "transferMoneyVisibility") bool transferMoneyVisibility,@JsonKey(name: "addMoneyLinkRequired") bool addMoneyLinkRequired,@JsonKey(name: "transferMoneyLinkRequired") bool transferMoneyLinkRequired,@JsonKey(name: "directConnect") bool directConnect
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
  return _then(_self.copyWith(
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: "bankCode")  String bankCode, @JsonKey(name: "bankName")  String bankName, @JsonKey(name: "bankShortName")  String bankShortName, @JsonKey(name: "logo")  String logo, @JsonKey(name: "accountType")  AccountType accountType, @JsonKey(name: "addMoneyVisibility")  bool addMoneyVisibility, @JsonKey(name: "transferMoneyVisibility")  bool transferMoneyVisibility, @JsonKey(name: "addMoneyLinkRequired")  bool addMoneyLinkRequired, @JsonKey(name: "transferMoneyLinkRequired")  bool transferMoneyLinkRequired, @JsonKey(name: "directConnect")  bool directConnect)?  $default,{required TResult orElse(),}) {final _that = this;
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: "bankCode")  String bankCode, @JsonKey(name: "bankName")  String bankName, @JsonKey(name: "bankShortName")  String bankShortName, @JsonKey(name: "logo")  String logo, @JsonKey(name: "accountType")  AccountType accountType, @JsonKey(name: "addMoneyVisibility")  bool addMoneyVisibility, @JsonKey(name: "transferMoneyVisibility")  bool transferMoneyVisibility, @JsonKey(name: "addMoneyLinkRequired")  bool addMoneyLinkRequired, @JsonKey(name: "transferMoneyLinkRequired")  bool transferMoneyLinkRequired, @JsonKey(name: "directConnect")  bool directConnect)  $default,) {final _that = this;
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: "bankCode")  String bankCode, @JsonKey(name: "bankName")  String bankName, @JsonKey(name: "bankShortName")  String bankShortName, @JsonKey(name: "logo")  String logo, @JsonKey(name: "accountType")  AccountType accountType, @JsonKey(name: "addMoneyVisibility")  bool addMoneyVisibility, @JsonKey(name: "transferMoneyVisibility")  bool transferMoneyVisibility, @JsonKey(name: "addMoneyLinkRequired")  bool addMoneyLinkRequired, @JsonKey(name: "transferMoneyLinkRequired")  bool transferMoneyLinkRequired, @JsonKey(name: "directConnect")  bool directConnect)?  $default,) {final _that = this;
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
  const _BankInfoModel({@JsonKey(name: "bankCode") required this.bankCode, @JsonKey(name: "bankName") required this.bankName, @JsonKey(name: "bankShortName") required this.bankShortName, @JsonKey(name: "logo") required this.logo, @JsonKey(name: "accountType") required this.accountType, @JsonKey(name: "addMoneyVisibility") required this.addMoneyVisibility, @JsonKey(name: "transferMoneyVisibility") required this.transferMoneyVisibility, @JsonKey(name: "addMoneyLinkRequired") required this.addMoneyLinkRequired, @JsonKey(name: "transferMoneyLinkRequired") required this.transferMoneyLinkRequired, @JsonKey(name: "directConnect") required this.directConnect});
  factory _BankInfoModel.fromJson(Map<String, dynamic> json) => _$BankInfoModelFromJson(json);

@override@JsonKey(name: "bankCode") final  String bankCode;
@override@JsonKey(name: "bankName") final  String bankName;
@override@JsonKey(name: "bankShortName") final  String bankShortName;
@override@JsonKey(name: "logo") final  String logo;
@override@JsonKey(name: "accountType") final  AccountType accountType;
@override@JsonKey(name: "addMoneyVisibility") final  bool addMoneyVisibility;
@override@JsonKey(name: "transferMoneyVisibility") final  bool transferMoneyVisibility;
@override@JsonKey(name: "addMoneyLinkRequired") final  bool addMoneyLinkRequired;
@override@JsonKey(name: "transferMoneyLinkRequired") final  bool transferMoneyLinkRequired;
@override@JsonKey(name: "directConnect") final  bool directConnect;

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
int get hashCode => Object.hash(runtimeType,bankCode,bankName,bankShortName,logo,accountType,addMoneyVisibility,transferMoneyVisibility,addMoneyLinkRequired,transferMoneyLinkRequired,directConnect);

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
@JsonKey(name: "bankCode") String bankCode,@JsonKey(name: "bankName") String bankName,@JsonKey(name: "bankShortName") String bankShortName,@JsonKey(name: "logo") String logo,@JsonKey(name: "accountType") AccountType accountType,@JsonKey(name: "addMoneyVisibility") bool addMoneyVisibility,@JsonKey(name: "transferMoneyVisibility") bool transferMoneyVisibility,@JsonKey(name: "addMoneyLinkRequired") bool addMoneyLinkRequired,@JsonKey(name: "transferMoneyLinkRequired") bool transferMoneyLinkRequired,@JsonKey(name: "directConnect") bool directConnect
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

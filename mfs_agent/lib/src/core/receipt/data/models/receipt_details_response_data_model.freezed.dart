// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'receipt_details_response_data_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReceiptDetailsResponseDataModel {

 String? get responseCode; String? get responseType; String? get responseMessage; List<BillingDataModel>? get billingData; String? get logo;
/// Create a copy of ReceiptDetailsResponseDataModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReceiptDetailsResponseDataModelCopyWith<ReceiptDetailsResponseDataModel> get copyWith => _$ReceiptDetailsResponseDataModelCopyWithImpl<ReceiptDetailsResponseDataModel>(this as ReceiptDetailsResponseDataModel, _$identity);

  /// Serializes this ReceiptDetailsResponseDataModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReceiptDetailsResponseDataModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReceiptDetailsResponseDataModel&&(identical(other.responseCode, _this.responseCode) || other.responseCode == _this.responseCode)&&(identical(other.responseType, _this.responseType) || other.responseType == _this.responseType)&&(identical(other.responseMessage, _this.responseMessage) || other.responseMessage == _this.responseMessage)&&const DeepCollectionEquality().equals(other.billingData, _this.billingData)&&(identical(other.logo, _this.logo) || other.logo == _this.logo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReceiptDetailsResponseDataModel;
  return Object.hash(runtimeType,_this.responseCode,_this.responseType,_this.responseMessage,const DeepCollectionEquality().hash(_this.billingData),_this.logo);
}

@override
String toString() {
  final _this = this as ReceiptDetailsResponseDataModel;
  return 'ReceiptDetailsResponseDataModel(responseCode: ${_this.responseCode}, responseType: ${_this.responseType}, responseMessage: ${_this.responseMessage}, billingData: ${_this.billingData}, logo: ${_this.logo})';
}


}

/// @nodoc
abstract mixin class $ReceiptDetailsResponseDataModelCopyWith<$Res>  {
  factory $ReceiptDetailsResponseDataModelCopyWith(ReceiptDetailsResponseDataModel value, $Res Function(ReceiptDetailsResponseDataModel) _then) = _$ReceiptDetailsResponseDataModelCopyWithImpl;
@useResult
$Res call({
 String? responseCode, String? responseType, String? responseMessage, List<BillingDataModel>? billingData, String? logo
});




}
/// @nodoc
class _$ReceiptDetailsResponseDataModelCopyWithImpl<$Res>
    implements $ReceiptDetailsResponseDataModelCopyWith<$Res> {
  _$ReceiptDetailsResponseDataModelCopyWithImpl(this._self, this._then);

  final ReceiptDetailsResponseDataModel _self;
  final $Res Function(ReceiptDetailsResponseDataModel) _then;

/// Create a copy of ReceiptDetailsResponseDataModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? responseCode = freezed,Object? responseType = freezed,Object? responseMessage = freezed,Object? billingData = freezed,Object? logo = freezed,}) {
  return _then(ReceiptDetailsResponseDataModel(
responseCode: freezed == responseCode ? _self.responseCode : responseCode // ignore: cast_nullable_to_non_nullable
as String?,responseType: freezed == responseType ? _self.responseType : responseType // ignore: cast_nullable_to_non_nullable
as String?,responseMessage: freezed == responseMessage ? _self.responseMessage : responseMessage // ignore: cast_nullable_to_non_nullable
as String?,billingData: freezed == billingData ? _self.billingData : billingData // ignore: cast_nullable_to_non_nullable
as List<BillingDataModel>?,logo: freezed == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReceiptDetailsResponseDataModel].
extension ReceiptDetailsResponseDataModelPatterns on ReceiptDetailsResponseDataModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReceiptDetailsResponseDataModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReceiptDetailsResponseDataModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReceiptDetailsResponseDataModel value)  $default,){
final _that = this;
switch (_that) {
case _ReceiptDetailsResponseDataModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReceiptDetailsResponseDataModel value)?  $default,){
final _that = this;
switch (_that) {
case _ReceiptDetailsResponseDataModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? responseCode,  String? responseType,  String? responseMessage,  List<BillingDataModel>? billingData,  String? logo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReceiptDetailsResponseDataModel() when $default != null:
return $default(_that.responseCode,_that.responseType,_that.responseMessage,_that.billingData,_that.logo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? responseCode,  String? responseType,  String? responseMessage,  List<BillingDataModel>? billingData,  String? logo)  $default,) {final _that = this;
switch (_that) {
case _ReceiptDetailsResponseDataModel():
return $default(_that.responseCode,_that.responseType,_that.responseMessage,_that.billingData,_that.logo);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? responseCode,  String? responseType,  String? responseMessage,  List<BillingDataModel>? billingData,  String? logo)?  $default,) {final _that = this;
switch (_that) {
case _ReceiptDetailsResponseDataModel() when $default != null:
return $default(_that.responseCode,_that.responseType,_that.responseMessage,_that.billingData,_that.logo);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _ReceiptDetailsResponseDataModel implements ReceiptDetailsResponseDataModel {
  const _ReceiptDetailsResponseDataModel({this.responseCode, this.responseType, this.responseMessage,  List<BillingDataModel>? billingData = const <BillingDataModel>[], this.logo = ''}): _billingData = billingData;
  factory _ReceiptDetailsResponseDataModel.fromJson(Map<String, dynamic> json) => _$ReceiptDetailsResponseDataModelFromJson(json);

@override final  String? responseCode;
@override final  String? responseType;
@override final  String? responseMessage;
 final  List<BillingDataModel>? _billingData;
@override@JsonKey() List<BillingDataModel>? get billingData {
  final value = _billingData;
  if (value == null) return null;
  if (_billingData is EqualUnmodifiableListView) return _billingData;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey() final  String? logo;

/// Create a copy of ReceiptDetailsResponseDataModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReceiptDetailsResponseDataModelCopyWith<_ReceiptDetailsResponseDataModel> get copyWith => __$ReceiptDetailsResponseDataModelCopyWithImpl<_ReceiptDetailsResponseDataModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReceiptDetailsResponseDataModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReceiptDetailsResponseDataModel&&(identical(other.responseCode, responseCode) || other.responseCode == responseCode)&&(identical(other.responseType, responseType) || other.responseType == responseType)&&(identical(other.responseMessage, responseMessage) || other.responseMessage == responseMessage)&&const DeepCollectionEquality().equals(other.billingData, _billingData)&&(identical(other.logo, logo) || other.logo == logo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,responseCode,responseType,responseMessage,const DeepCollectionEquality().hash(_billingData),logo);
}

@override
String toString() {
    return 'ReceiptDetailsResponseDataModel(responseCode: $responseCode, responseType: $responseType, responseMessage: $responseMessage, billingData: $billingData, logo: $logo)';
}


}

/// @nodoc
abstract mixin class _$ReceiptDetailsResponseDataModelCopyWith<$Res> implements $ReceiptDetailsResponseDataModelCopyWith<$Res> {
  factory _$ReceiptDetailsResponseDataModelCopyWith(_ReceiptDetailsResponseDataModel value, $Res Function(_ReceiptDetailsResponseDataModel) _then) = __$ReceiptDetailsResponseDataModelCopyWithImpl;
@override @useResult
$Res call({
 String? responseCode, String? responseType, String? responseMessage, List<BillingDataModel>? billingData, String? logo
});




}
/// @nodoc
class __$ReceiptDetailsResponseDataModelCopyWithImpl<$Res>
    implements _$ReceiptDetailsResponseDataModelCopyWith<$Res> {
  __$ReceiptDetailsResponseDataModelCopyWithImpl(this._self, this._then);

  final _ReceiptDetailsResponseDataModel _self;
  final $Res Function(_ReceiptDetailsResponseDataModel) _then;

/// Create a copy of ReceiptDetailsResponseDataModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? responseCode = freezed,Object? responseType = freezed,Object? responseMessage = freezed,Object? billingData = freezed,Object? logo = freezed,}) {
  return _then(_ReceiptDetailsResponseDataModel(
responseCode: freezed == responseCode ? _self.responseCode : responseCode // ignore: cast_nullable_to_non_nullable
as String?,responseType: freezed == responseType ? _self.responseType : responseType // ignore: cast_nullable_to_non_nullable
as String?,responseMessage: freezed == responseMessage ? _self.responseMessage : responseMessage // ignore: cast_nullable_to_non_nullable
as String?,billingData: freezed == billingData ? _self._billingData : billingData // ignore: cast_nullable_to_non_nullable
as List<BillingDataModel>?,logo: freezed == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

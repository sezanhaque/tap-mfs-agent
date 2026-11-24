// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'billing_data_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BillingDataModel {

 String? get title; List<BillDetailsModel>? get billDetails;
/// Create a copy of BillingDataModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BillingDataModelCopyWith<BillingDataModel> get copyWith => _$BillingDataModelCopyWithImpl<BillingDataModel>(this as BillingDataModel, _$identity);

  /// Serializes this BillingDataModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BillingDataModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BillingDataModel&&(identical(other.title, _this.title) || other.title == _this.title)&&const DeepCollectionEquality().equals(other.billDetails, _this.billDetails));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BillingDataModel;
  return Object.hash(runtimeType,_this.title,const DeepCollectionEquality().hash(_this.billDetails));
}

@override
String toString() {
  final _this = this as BillingDataModel;
  return 'BillingDataModel(title: ${_this.title}, billDetails: ${_this.billDetails})';
}


}

/// @nodoc
abstract mixin class $BillingDataModelCopyWith<$Res>  {
  factory $BillingDataModelCopyWith(BillingDataModel value, $Res Function(BillingDataModel) _then) = _$BillingDataModelCopyWithImpl;
@useResult
$Res call({
 String? title, List<BillDetailsModel>? billDetails
});




}
/// @nodoc
class _$BillingDataModelCopyWithImpl<$Res>
    implements $BillingDataModelCopyWith<$Res> {
  _$BillingDataModelCopyWithImpl(this._self, this._then);

  final BillingDataModel _self;
  final $Res Function(BillingDataModel) _then;

/// Create a copy of BillingDataModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = freezed,Object? billDetails = freezed,}) {
  return _then(BillingDataModel(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,billDetails: freezed == billDetails ? _self.billDetails : billDetails // ignore: cast_nullable_to_non_nullable
as List<BillDetailsModel>?,
  ));
}

}


/// Adds pattern-matching-related methods to [BillingDataModel].
extension BillingDataModelPatterns on BillingDataModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BillingDataModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BillingDataModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BillingDataModel value)  $default,){
final _that = this;
switch (_that) {
case _BillingDataModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BillingDataModel value)?  $default,){
final _that = this;
switch (_that) {
case _BillingDataModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? title,  List<BillDetailsModel>? billDetails)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BillingDataModel() when $default != null:
return $default(_that.title,_that.billDetails);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? title,  List<BillDetailsModel>? billDetails)  $default,) {final _that = this;
switch (_that) {
case _BillingDataModel():
return $default(_that.title,_that.billDetails);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? title,  List<BillDetailsModel>? billDetails)?  $default,) {final _that = this;
switch (_that) {
case _BillingDataModel() when $default != null:
return $default(_that.title,_that.billDetails);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _BillingDataModel implements BillingDataModel {
  const _BillingDataModel({this.title,  List<BillDetailsModel>? billDetails = const <BillDetailsModel>[]}): _billDetails = billDetails;
  factory _BillingDataModel.fromJson(Map<String, dynamic> json) => _$BillingDataModelFromJson(json);

@override final  String? title;
 final  List<BillDetailsModel>? _billDetails;
@override@JsonKey() List<BillDetailsModel>? get billDetails {
  final value = _billDetails;
  if (value == null) return null;
  if (_billDetails is EqualUnmodifiableListView) return _billDetails;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of BillingDataModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BillingDataModelCopyWith<_BillingDataModel> get copyWith => __$BillingDataModelCopyWithImpl<_BillingDataModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BillingDataModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BillingDataModel&&(identical(other.title, title) || other.title == title)&&const DeepCollectionEquality().equals(other.billDetails, _billDetails));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,title,const DeepCollectionEquality().hash(_billDetails));
}

@override
String toString() {
    return 'BillingDataModel(title: $title, billDetails: $billDetails)';
}


}

/// @nodoc
abstract mixin class _$BillingDataModelCopyWith<$Res> implements $BillingDataModelCopyWith<$Res> {
  factory _$BillingDataModelCopyWith(_BillingDataModel value, $Res Function(_BillingDataModel) _then) = __$BillingDataModelCopyWithImpl;
@override @useResult
$Res call({
 String? title, List<BillDetailsModel>? billDetails
});




}
/// @nodoc
class __$BillingDataModelCopyWithImpl<$Res>
    implements _$BillingDataModelCopyWith<$Res> {
  __$BillingDataModelCopyWithImpl(this._self, this._then);

  final _BillingDataModel _self;
  final $Res Function(_BillingDataModel) _then;

/// Create a copy of BillingDataModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = freezed,Object? billDetails = freezed,}) {
  return _then(_BillingDataModel(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,billDetails: freezed == billDetails ? _self._billDetails : billDetails // ignore: cast_nullable_to_non_nullable
as List<BillDetailsModel>?,
  ));
}


}

// dart format on

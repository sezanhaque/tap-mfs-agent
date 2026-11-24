// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bill_details_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BillDetailsModel {

 String? get label; String? get value;
/// Create a copy of BillDetailsModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BillDetailsModelCopyWith<BillDetailsModel> get copyWith => _$BillDetailsModelCopyWithImpl<BillDetailsModel>(this as BillDetailsModel, _$identity);

  /// Serializes this BillDetailsModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BillDetailsModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BillDetailsModel&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.value, _this.value) || other.value == _this.value));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BillDetailsModel;
  return Object.hash(runtimeType,_this.label,_this.value);
}

@override
String toString() {
  final _this = this as BillDetailsModel;
  return 'BillDetailsModel(label: ${_this.label}, value: ${_this.value})';
}


}

/// @nodoc
abstract mixin class $BillDetailsModelCopyWith<$Res>  {
  factory $BillDetailsModelCopyWith(BillDetailsModel value, $Res Function(BillDetailsModel) _then) = _$BillDetailsModelCopyWithImpl;
@useResult
$Res call({
 String? label, String? value
});




}
/// @nodoc
class _$BillDetailsModelCopyWithImpl<$Res>
    implements $BillDetailsModelCopyWith<$Res> {
  _$BillDetailsModelCopyWithImpl(this._self, this._then);

  final BillDetailsModel _self;
  final $Res Function(BillDetailsModel) _then;

/// Create a copy of BillDetailsModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = freezed,Object? value = freezed,}) {
  return _then(BillDetailsModel(
label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BillDetailsModel].
extension BillDetailsModelPatterns on BillDetailsModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BillDetailsModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BillDetailsModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BillDetailsModel value)  $default,){
final _that = this;
switch (_that) {
case _BillDetailsModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BillDetailsModel value)?  $default,){
final _that = this;
switch (_that) {
case _BillDetailsModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? label,  String? value)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BillDetailsModel() when $default != null:
return $default(_that.label,_that.value);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? label,  String? value)  $default,) {final _that = this;
switch (_that) {
case _BillDetailsModel():
return $default(_that.label,_that.value);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? label,  String? value)?  $default,) {final _that = this;
switch (_that) {
case _BillDetailsModel() when $default != null:
return $default(_that.label,_that.value);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BillDetailsModel implements BillDetailsModel {
  const _BillDetailsModel({this.label, this.value});
  factory _BillDetailsModel.fromJson(Map<String, dynamic> json) => _$BillDetailsModelFromJson(json);

@override final  String? label;
@override final  String? value;

/// Create a copy of BillDetailsModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BillDetailsModelCopyWith<_BillDetailsModel> get copyWith => __$BillDetailsModelCopyWithImpl<_BillDetailsModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BillDetailsModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BillDetailsModel&&(identical(other.label, label) || other.label == label)&&(identical(other.value, value) || other.value == value));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,label,value);
}

@override
String toString() {
    return 'BillDetailsModel(label: $label, value: $value)';
}


}

/// @nodoc
abstract mixin class _$BillDetailsModelCopyWith<$Res> implements $BillDetailsModelCopyWith<$Res> {
  factory _$BillDetailsModelCopyWith(_BillDetailsModel value, $Res Function(_BillDetailsModel) _then) = __$BillDetailsModelCopyWithImpl;
@override @useResult
$Res call({
 String? label, String? value
});




}
/// @nodoc
class __$BillDetailsModelCopyWithImpl<$Res>
    implements _$BillDetailsModelCopyWith<$Res> {
  __$BillDetailsModelCopyWithImpl(this._self, this._then);

  final _BillDetailsModel _self;
  final $Res Function(_BillDetailsModel) _then;

/// Create a copy of BillDetailsModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = freezed,Object? value = freezed,}) {
  return _then(_BillDetailsModel(
label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

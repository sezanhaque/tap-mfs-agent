// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'statement_item_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StatementItemModel {

@JsonKey(fromJson: _text) String get transactionType;@JsonKey(fromJson: _amount) double get amount;@JsonKey(fromJson: _text) String get transactionDate;@JsonKey(fromJson: _text) String get txCode;@JsonKey(fromJson: _text) String get senderNumber;@JsonKey(fromJson: _text) String get receiverNumber;@JsonKey(fromJson: _text) String get senderName;@JsonKey(fromJson: _text) String get receiverName;@JsonKey(fromJson: _text) String get actionType;/// The wire flag; `null` when absent or not a bool.
@JsonKey(fromJson: _flag) bool? get isDownloadable;
/// Create a copy of StatementItemModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StatementItemModelCopyWith<StatementItemModel> get copyWith => _$StatementItemModelCopyWithImpl<StatementItemModel>(this as StatementItemModel, _$identity);

  /// Serializes this StatementItemModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StatementItemModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StatementItemModel&&(identical(other.transactionType, _this.transactionType) || other.transactionType == _this.transactionType)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.transactionDate, _this.transactionDate) || other.transactionDate == _this.transactionDate)&&(identical(other.txCode, _this.txCode) || other.txCode == _this.txCode)&&(identical(other.senderNumber, _this.senderNumber) || other.senderNumber == _this.senderNumber)&&(identical(other.receiverNumber, _this.receiverNumber) || other.receiverNumber == _this.receiverNumber)&&(identical(other.senderName, _this.senderName) || other.senderName == _this.senderName)&&(identical(other.receiverName, _this.receiverName) || other.receiverName == _this.receiverName)&&(identical(other.actionType, _this.actionType) || other.actionType == _this.actionType)&&(identical(other.isDownloadable, _this.isDownloadable) || other.isDownloadable == _this.isDownloadable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StatementItemModel;
  return Object.hash(runtimeType,_this.transactionType,_this.amount,_this.transactionDate,_this.txCode,_this.senderNumber,_this.receiverNumber,_this.senderName,_this.receiverName,_this.actionType,_this.isDownloadable);
}

@override
String toString() {
  final _this = this as StatementItemModel;
  return 'StatementItemModel(transactionType: ${_this.transactionType}, amount: ${_this.amount}, transactionDate: ${_this.transactionDate}, txCode: ${_this.txCode}, senderNumber: ${_this.senderNumber}, receiverNumber: ${_this.receiverNumber}, senderName: ${_this.senderName}, receiverName: ${_this.receiverName}, actionType: ${_this.actionType}, isDownloadable: ${_this.isDownloadable})';
}


}

/// @nodoc
abstract mixin class $StatementItemModelCopyWith<$Res>  {
  factory $StatementItemModelCopyWith(StatementItemModel value, $Res Function(StatementItemModel) _then) = _$StatementItemModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _text) String transactionType,@JsonKey(fromJson: _amount) double amount,@JsonKey(fromJson: _text) String transactionDate,@JsonKey(fromJson: _text) String txCode,@JsonKey(fromJson: _text) String senderNumber,@JsonKey(fromJson: _text) String receiverNumber,@JsonKey(fromJson: _text) String senderName,@JsonKey(fromJson: _text) String receiverName,@JsonKey(fromJson: _text) String actionType,@JsonKey(fromJson: _flag) bool? isDownloadable
});




}
/// @nodoc
class _$StatementItemModelCopyWithImpl<$Res>
    implements $StatementItemModelCopyWith<$Res> {
  _$StatementItemModelCopyWithImpl(this._self, this._then);

  final StatementItemModel _self;
  final $Res Function(StatementItemModel) _then;

/// Create a copy of StatementItemModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? transactionType = null,Object? amount = null,Object? transactionDate = null,Object? txCode = null,Object? senderNumber = null,Object? receiverNumber = null,Object? senderName = null,Object? receiverName = null,Object? actionType = null,Object? isDownloadable = freezed,}) {
  return _then(StatementItemModel(
transactionType: null == transactionType ? _self.transactionType : transactionType // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,transactionDate: null == transactionDate ? _self.transactionDate : transactionDate // ignore: cast_nullable_to_non_nullable
as String,txCode: null == txCode ? _self.txCode : txCode // ignore: cast_nullable_to_non_nullable
as String,senderNumber: null == senderNumber ? _self.senderNumber : senderNumber // ignore: cast_nullable_to_non_nullable
as String,receiverNumber: null == receiverNumber ? _self.receiverNumber : receiverNumber // ignore: cast_nullable_to_non_nullable
as String,senderName: null == senderName ? _self.senderName : senderName // ignore: cast_nullable_to_non_nullable
as String,receiverName: null == receiverName ? _self.receiverName : receiverName // ignore: cast_nullable_to_non_nullable
as String,actionType: null == actionType ? _self.actionType : actionType // ignore: cast_nullable_to_non_nullable
as String,isDownloadable: freezed == isDownloadable ? _self.isDownloadable : isDownloadable // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [StatementItemModel].
extension StatementItemModelPatterns on StatementItemModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StatementItemModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StatementItemModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StatementItemModel value)  $default,){
final _that = this;
switch (_that) {
case _StatementItemModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StatementItemModel value)?  $default,){
final _that = this;
switch (_that) {
case _StatementItemModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _text)  String transactionType, @JsonKey(fromJson: _amount)  double amount, @JsonKey(fromJson: _text)  String transactionDate, @JsonKey(fromJson: _text)  String txCode, @JsonKey(fromJson: _text)  String senderNumber, @JsonKey(fromJson: _text)  String receiverNumber, @JsonKey(fromJson: _text)  String senderName, @JsonKey(fromJson: _text)  String receiverName, @JsonKey(fromJson: _text)  String actionType, @JsonKey(fromJson: _flag)  bool? isDownloadable)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StatementItemModel() when $default != null:
return $default(_that.transactionType,_that.amount,_that.transactionDate,_that.txCode,_that.senderNumber,_that.receiverNumber,_that.senderName,_that.receiverName,_that.actionType,_that.isDownloadable);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _text)  String transactionType, @JsonKey(fromJson: _amount)  double amount, @JsonKey(fromJson: _text)  String transactionDate, @JsonKey(fromJson: _text)  String txCode, @JsonKey(fromJson: _text)  String senderNumber, @JsonKey(fromJson: _text)  String receiverNumber, @JsonKey(fromJson: _text)  String senderName, @JsonKey(fromJson: _text)  String receiverName, @JsonKey(fromJson: _text)  String actionType, @JsonKey(fromJson: _flag)  bool? isDownloadable)  $default,) {final _that = this;
switch (_that) {
case _StatementItemModel():
return $default(_that.transactionType,_that.amount,_that.transactionDate,_that.txCode,_that.senderNumber,_that.receiverNumber,_that.senderName,_that.receiverName,_that.actionType,_that.isDownloadable);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _text)  String transactionType, @JsonKey(fromJson: _amount)  double amount, @JsonKey(fromJson: _text)  String transactionDate, @JsonKey(fromJson: _text)  String txCode, @JsonKey(fromJson: _text)  String senderNumber, @JsonKey(fromJson: _text)  String receiverNumber, @JsonKey(fromJson: _text)  String senderName, @JsonKey(fromJson: _text)  String receiverName, @JsonKey(fromJson: _text)  String actionType, @JsonKey(fromJson: _flag)  bool? isDownloadable)?  $default,) {final _that = this;
switch (_that) {
case _StatementItemModel() when $default != null:
return $default(_that.transactionType,_that.amount,_that.transactionDate,_that.txCode,_that.senderNumber,_that.receiverNumber,_that.senderName,_that.receiverName,_that.actionType,_that.isDownloadable);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StatementItemModel implements StatementItemModel {
  const _StatementItemModel({@JsonKey(fromJson: _text) required this.transactionType, @JsonKey(fromJson: _amount) required this.amount, @JsonKey(fromJson: _text) required this.transactionDate, @JsonKey(fromJson: _text) required this.txCode, @JsonKey(fromJson: _text) required this.senderNumber, @JsonKey(fromJson: _text) required this.receiverNumber, @JsonKey(fromJson: _text) required this.senderName, @JsonKey(fromJson: _text) required this.receiverName, @JsonKey(fromJson: _text) required this.actionType, @JsonKey(fromJson: _flag) this.isDownloadable});
  factory _StatementItemModel.fromJson(Map<String, dynamic> json) => _$StatementItemModelFromJson(json);

@override@JsonKey(fromJson: _text) final  String transactionType;
@override@JsonKey(fromJson: _amount) final  double amount;
@override@JsonKey(fromJson: _text) final  String transactionDate;
@override@JsonKey(fromJson: _text) final  String txCode;
@override@JsonKey(fromJson: _text) final  String senderNumber;
@override@JsonKey(fromJson: _text) final  String receiverNumber;
@override@JsonKey(fromJson: _text) final  String senderName;
@override@JsonKey(fromJson: _text) final  String receiverName;
@override@JsonKey(fromJson: _text) final  String actionType;
/// The wire flag; `null` when absent or not a bool.
@override@JsonKey(fromJson: _flag) final  bool? isDownloadable;

/// Create a copy of StatementItemModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StatementItemModelCopyWith<_StatementItemModel> get copyWith => __$StatementItemModelCopyWithImpl<_StatementItemModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StatementItemModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StatementItemModel&&(identical(other.transactionType, transactionType) || other.transactionType == transactionType)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.transactionDate, transactionDate) || other.transactionDate == transactionDate)&&(identical(other.txCode, txCode) || other.txCode == txCode)&&(identical(other.senderNumber, senderNumber) || other.senderNumber == senderNumber)&&(identical(other.receiverNumber, receiverNumber) || other.receiverNumber == receiverNumber)&&(identical(other.senderName, senderName) || other.senderName == senderName)&&(identical(other.receiverName, receiverName) || other.receiverName == receiverName)&&(identical(other.actionType, actionType) || other.actionType == actionType)&&(identical(other.isDownloadable, isDownloadable) || other.isDownloadable == isDownloadable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,transactionType,amount,transactionDate,txCode,senderNumber,receiverNumber,senderName,receiverName,actionType,isDownloadable);
}

@override
String toString() {
    return 'StatementItemModel(transactionType: $transactionType, amount: $amount, transactionDate: $transactionDate, txCode: $txCode, senderNumber: $senderNumber, receiverNumber: $receiverNumber, senderName: $senderName, receiverName: $receiverName, actionType: $actionType, isDownloadable: $isDownloadable)';
}


}

/// @nodoc
abstract mixin class _$StatementItemModelCopyWith<$Res> implements $StatementItemModelCopyWith<$Res> {
  factory _$StatementItemModelCopyWith(_StatementItemModel value, $Res Function(_StatementItemModel) _then) = __$StatementItemModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _text) String transactionType,@JsonKey(fromJson: _amount) double amount,@JsonKey(fromJson: _text) String transactionDate,@JsonKey(fromJson: _text) String txCode,@JsonKey(fromJson: _text) String senderNumber,@JsonKey(fromJson: _text) String receiverNumber,@JsonKey(fromJson: _text) String senderName,@JsonKey(fromJson: _text) String receiverName,@JsonKey(fromJson: _text) String actionType,@JsonKey(fromJson: _flag) bool? isDownloadable
});




}
/// @nodoc
class __$StatementItemModelCopyWithImpl<$Res>
    implements _$StatementItemModelCopyWith<$Res> {
  __$StatementItemModelCopyWithImpl(this._self, this._then);

  final _StatementItemModel _self;
  final $Res Function(_StatementItemModel) _then;

/// Create a copy of StatementItemModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? transactionType = null,Object? amount = null,Object? transactionDate = null,Object? txCode = null,Object? senderNumber = null,Object? receiverNumber = null,Object? senderName = null,Object? receiverName = null,Object? actionType = null,Object? isDownloadable = freezed,}) {
  return _then(_StatementItemModel(
transactionType: null == transactionType ? _self.transactionType : transactionType // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,transactionDate: null == transactionDate ? _self.transactionDate : transactionDate // ignore: cast_nullable_to_non_nullable
as String,txCode: null == txCode ? _self.txCode : txCode // ignore: cast_nullable_to_non_nullable
as String,senderNumber: null == senderNumber ? _self.senderNumber : senderNumber // ignore: cast_nullable_to_non_nullable
as String,receiverNumber: null == receiverNumber ? _self.receiverNumber : receiverNumber // ignore: cast_nullable_to_non_nullable
as String,senderName: null == senderName ? _self.senderName : senderName // ignore: cast_nullable_to_non_nullable
as String,receiverName: null == receiverName ? _self.receiverName : receiverName // ignore: cast_nullable_to_non_nullable
as String,actionType: null == actionType ? _self.actionType : actionType // ignore: cast_nullable_to_non_nullable
as String,isDownloadable: freezed == isDownloadable ? _self.isDownloadable : isDownloadable // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on

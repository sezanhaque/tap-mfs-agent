import 'package:freezed_annotation/freezed_annotation.dart';

part 'bill_details_model.freezed.dart';
part 'bill_details_model.g.dart';

@freezed
sealed class BillDetailsModel with _$BillDetailsModel {
  const factory BillDetailsModel({String? label, String? value}) =
      _BillDetailsModel;

  factory BillDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$BillDetailsModelFromJson(json);
}

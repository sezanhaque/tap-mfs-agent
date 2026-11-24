// `@JsonSerializable` on a Freezed factory is forwarded to the generated class,
// which the analyzer cannot see (see lib/models/fund_transfer/bank_info_model).
// ignore_for_file: invalid_annotation_target

import 'package:agentapp/src/core/receipt/data/models/bill_details_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'billing_data_model.freezed.dart';
part 'billing_data_model.g.dart';

@freezed
sealed class BillingDataModel with _$BillingDataModel {
  // explicitToJson: toJson nests the rows as maps, not as model objects.
  @JsonSerializable(explicitToJson: true)
  const factory BillingDataModel({
    String? title,
    @Default(<BillDetailsModel>[]) List<BillDetailsModel>? billDetails,
  }) = _BillingDataModel;

  factory BillingDataModel.fromJson(Map<String, dynamic> json) =>
      _$BillingDataModelFromJson(json);
}

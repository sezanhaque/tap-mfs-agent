// `@JsonSerializable` on a Freezed factory is forwarded to the generated class,
// which the analyzer cannot see (see lib/models/fund_transfer/bank_info_model).
// ignore_for_file: invalid_annotation_target

import 'package:agentapp/src/core/receipt/data/models/billing_data_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'receipt_details_response_data_model.freezed.dart';
part 'receipt_details_response_data_model.g.dart';

@freezed
sealed class ReceiptDetailsResponseDataModel
    with _$ReceiptDetailsResponseDataModel {
  // explicitToJson: toJson nests the sections as maps, not as model objects.
  @JsonSerializable(explicitToJson: true)
  const factory ReceiptDetailsResponseDataModel({
    String? responseCode,
    String? responseType,
    String? responseMessage,
    @Default(<BillingDataModel>[]) List<BillingDataModel>? billingData,
    @Default('') String? logo,
  }) = _ReceiptDetailsResponseDataModel;

  factory ReceiptDetailsResponseDataModel.fromJson(Map<String, dynamic> json) =>
      _$ReceiptDetailsResponseDataModelFromJson(json);
}

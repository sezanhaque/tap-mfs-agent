// `@JsonKey` on a Freezed constructor parameter is forwarded to the generated
// field, which the analyzer cannot see. This is the workaround Freezed
// documents for that false positive.
// ignore_for_file: invalid_annotation_target

import 'package:agentapp/src/features/statement/domain/entities/statement_item.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'statement_item_model.freezed.dart';
part 'statement_item_model.g.dart';

/// One `statement` row as the server sends it. Every field tolerates null and
/// number-or-string (msisdns arrive as numbers), so a row never fails to parse.
@freezed
sealed class StatementItemModel with _$StatementItemModel {
  const factory StatementItemModel({
    @JsonKey(fromJson: _text) required String transactionType,
    @JsonKey(fromJson: _amount) required double amount,
    @JsonKey(fromJson: _text) required String transactionDate,
    @JsonKey(fromJson: _text) required String txCode,
    @JsonKey(fromJson: _text) required String senderNumber,
    @JsonKey(fromJson: _text) required String receiverNumber,
    @JsonKey(fromJson: _text) required String senderName,
    @JsonKey(fromJson: _text) required String receiverName,
    @JsonKey(fromJson: _text) required String actionType,

    /// The wire flag; `null` when absent or not a bool.
    @JsonKey(fromJson: _flag) bool? isDownloadable,
  }) = _StatementItemModel;

  factory StatementItemModel.fromJson(Map<String, dynamic> json) =>
      _$StatementItemModelFromJson(json);
}

extension StatementItemModelX on StatementItemModel {
  /// [isListed] decides when the server sent no flag. A row without a
  /// transaction ID has nothing to download.
  StatementItem toEntity(bool Function(String transactionType) isListed) =>
      StatementItem(
        transactionType: transactionType,
        receiverName: receiverName,
        receiverNumber: receiverNumber,
        amount: amount,
        transactionDate: transactionDate,
        txCode: txCode,
        actionType: actionType,
        senderName: senderName,
        senderNumber: senderNumber,
        isDownloadable:
            txCode.trim().isNotEmpty &&
            (isDownloadable ?? isListed(transactionType)),
      );
}

String _text(Object? v) => switch (v) {
  String() => v,
  // 8.8E12 and 8801711111111.0 must both read as 8801711111111.
  double() when v.isFinite && v == v.truncateToDouble() => v.toStringAsFixed(0),
  num() => v.toString(),
  _ => '',
};

double _amount(Object? v) {
  final amount = switch (v) {
    num() => v.toDouble(),
    String() => double.tryParse(v.trim()),
    _ => null,
  };
  // "NaN", "Infinity" and "1e999" parse, but are not money.
  return amount != null && amount.isFinite ? amount : 0;
}

bool? _flag(Object? v) => v is bool ? v : null;

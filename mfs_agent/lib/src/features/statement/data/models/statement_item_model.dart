import 'package:agentapp/src/features/statement/domain/entities/statement_item.dart';

/// One `statement` row as the server sends it. Every field tolerates null and
/// number-or-string (msisdns arrive as numbers), so a row never fails to parse.
class StatementItemModel {
  StatementItemModel.fromJson(Map<String, dynamic> json)
    : transactionType = _text(json['transactionType']),
      amount = _amount(json['amount']),
      transactionDate = _text(json['transactionDate']),
      txCode = _text(json['txCode']),
      senderNumber = _text(json['senderNumber']),
      receiverNumber = _text(json['receiverNumber']),
      senderName = _text(json['senderName']),
      receiverName = _text(json['receiverName']),
      actionType = _text(json['actionType']),
      isDownloadable = json['isDownloadable'] is bool
          ? json['isDownloadable'] as bool
          : null;

  final String transactionType;
  final double amount;
  final String transactionDate;
  final String txCode;
  final String senderNumber;
  final String receiverNumber;
  final String senderName;
  final String receiverName;
  final String actionType;

  /// The wire flag; `null` when absent or not a bool.
  final bool? isDownloadable;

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

double _amount(Object? v) => switch (v) {
  num() => v.toDouble(),
  String() => double.tryParse(v.trim()) ?? 0,
  _ => 0,
};

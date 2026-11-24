import 'package:equatable/equatable.dart';

/// Direction of money on one statement row. Anything that is not `CREDIT` or
/// `DEBIT` (a new value, a typo, null) is [unknown] and renders neutrally.
enum StatementActionType {
  credit,
  debit,
  unknown;

  static StatementActionType parse(String? raw) =>
      switch (raw?.trim().toUpperCase()) {
        'CREDIT' => credit,
        'DEBIT' => debit,
        _ => unknown,
      };
}

/// One row of the mini statement.
class StatementItem extends Equatable {
  const StatementItem({
    required this.transactionType,
    required this.receiverName,
    required this.receiverNumber,
    required this.amount,
    required this.transactionDate,
    required this.txCode,
    required this.actionType,
    this.senderName = '',
    this.senderNumber = '',
    this.isDownloadable = false,
  });

  final String transactionType;
  final String senderName;

  /// As the server sent it (`8801733333333`); display drops the `88`.
  final String senderNumber;
  final String receiverName;
  final String receiverNumber;
  final double amount;

  /// As the server sent it; parsed at render time, a row must show even when
  /// the format is unexpected.
  final String transactionDate;

  /// The transaction ID.
  final String txCode;

  /// `CREDIT` or `DEBIT`, compared case-insensitively. See [action].
  final String actionType;

  /// Whether the row can open a backend receipt.
  final bool isDownloadable;

  StatementActionType get action => StatementActionType.parse(actionType);

  bool get isCredit => action == StatementActionType.credit;

  bool get isDebit => action == StatementActionType.debit;

  /// Who paid us on a credit, whom we paid on a debit; the receiver when the
  /// direction is unknown.
  String get counterpartyName => isCredit ? senderName : receiverName;

  String get counterpartyNumber => isCredit ? senderNumber : receiverNumber;

  /// [counterpartyName], or the number when the name is blank.
  String get displayName {
    final name = counterpartyName.trim();
    return name.isNotEmpty ? name : counterpartyNumber.trim();
  }

  @override
  List<Object?> get props => [
    transactionType,
    senderName,
    senderNumber,
    receiverName,
    receiverNumber,
    amount,
    transactionDate,
    txCode,
    actionType,
    isDownloadable,
  ];
}

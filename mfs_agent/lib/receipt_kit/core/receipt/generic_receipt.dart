import 'package:equatable/equatable.dart';

import 'receipt_data.dart';

/// Everything the generic receipt picture shows, already translated. No
/// charge, total or balance: the generic receipt never shows them.
final class GenericReceipt extends Equatable {
  const GenericReceipt({
    required this.title,
    required this.rows,
    required this.txIdLabel,
    required this.txId,
    this.partyName = '',
    this.partyNumber = '',
  });

  /// E.g. "Cash Out".
  final String title;

  /// The other side of the transaction: a person, bank or biller.
  final String partyName;

  /// Mobile or account number; `''` when unknown.
  final String partyNumber;

  /// Time, Amount and any extra rows, in drawing order.
  final List<ReceiptRow> rows;

  final String txIdLabel;

  /// `''` is allowed and draws as `-`.
  final String txId;

  /// `false` means no counterparty card.
  bool get hasParty =>
      partyName.trim().isNotEmpty || partyNumber.trim().isNotEmpty;

  /// [partyName], or the number standing in for a party known by number only.
  String get displayName => partyName.trim().isEmpty ? partyNumber : partyName;

  /// [partyNumber], unless it already stands in for the name: never drawn
  /// twice.
  String get displayNumber => partyName.trim().isEmpty ? '' : partyNumber;

  @override
  List<Object?> get props => [
    title,
    partyName,
    partyNumber,
    rows,
    txIdLabel,
    txId,
  ];
}

import 'package:agentapp/receipt_kit/core/receipt/receipt.dart';
import 'package:agentapp/src/features/statement/domain/entities/statement_item.dart';
import 'package:agentapp/util/money_format.dart';
import 'package:intl/intl.dart';

/// The labels the sheet needs, already translated by the feature.
final class StatementDetailLabels {
  const StatementDetailLabels({
    required this.name,
    required this.time,
    required this.amount,
    required this.number,
    required this.transactionId,
  });

  final String name;
  final String time;
  final String amount;
  final String number;
  final String transactionId;
}

/// Rows for the detail sheet: Name, Time, Amount, Number, Transaction ID. A
/// debit amount carries `- `; a blank value shows `-`.
List<ReceiptRow> mapStatementDetails(
  StatementItem item, {
  required StatementDetailLabels labels,
}) {
  final number = displayMsisdn(item.counterpartyNumber);
  final name = item.counterpartyName.trim();
  final amount = formatMoney(item.amount);

  return [
    _row(labels.name, name.isEmpty ? number : name),
    _row(labels.time, _time(item.transactionDate)),
    _row(labels.amount, item.isDebit ? '- $amount' : amount),
    _row(labels.number, number),
    _row(labels.transactionId, item.txCode.trim()),
  ];
}

/// A [GenericReceipt] for a row without a backend receipt. The counterparty is
/// the party; [fallbackTitle] stands in for a blank transaction type. The
/// amount is plain, with no sign.
GenericReceipt mapStatementGenericReceipt(
  StatementItem item, {
  required StatementDetailLabels labels,
  required String fallbackTitle,
}) {
  final type = item.transactionType.trim();
  return GenericReceipt(
    title: type.isEmpty ? fallbackTitle : type,
    partyName: item.counterpartyName.trim(),
    partyNumber: displayMsisdn(item.counterpartyNumber),
    rows: [
      _row(labels.time, _time(item.transactionDate)),
      _row(labels.amount, formatMoney(item.amount)),
    ],
    txIdLabel: labels.transactionId,
    txId: item.txCode.trim(),
  );
}

/// `8801687407370` becomes `01687407370`; anything else is returned trimmed.
String displayMsisdn(String raw) {
  final number = raw.trim();
  return number.startsWith('880') && number.length > 3
      ? number.substring(2)
      : number;
}

ReceiptRow _row(String label, String value) =>
    ReceiptRow(label: label, value: value.isEmpty ? '-' : value);

/// `15 Mar 2024, 03:05 PM`; an unparseable date is shown raw.
String _time(String raw) {
  final text = raw.trim();
  final parsed = DateTime.tryParse(text);
  return parsed == null
      ? text
      : DateFormat('dd MMM yyyy, hh:mm a').format(parsed);
}

import 'receipt_data.dart';

/// Picks the rows a printed receipt sets apart — larger type with a dashed
/// rule above and below. Emphasis is a **print-only** treatment: the screen
/// paper and the saved picture draw every row alike.
///
/// A rule is data so an app can ship its own list; `defaultReceiptEmphasisRules`
/// is TAP's.
sealed class ReceiptEmphasisRule {
  const ReceiptEmphasisRule();

  bool matches(ReceiptRow row);
}

/// Matches when the row's label contains any of [fragments], case-insensitively
/// — `['token']` catches "Token No." and "Prepaid token".
final class LabelContainsRule extends ReceiptEmphasisRule {
  const LabelContainsRule(this.fragments);

  final List<String> fragments;

  @override
  bool matches(ReceiptRow row) {
    final label = row.label.toLowerCase();
    return fragments.any(
      (f) => f.isNotEmpty && label.contains(f.toLowerCase()),
    );
  }
}

/// TAP's rules: prepaid utility tokens are what the customer has to type into
/// the meter, so they print large.
const List<ReceiptEmphasisRule> defaultReceiptEmphasisRules = [
  LabelContainsRule(['token']),
];

extension ReceiptEmphasisRulesX on List<ReceiptEmphasisRule> {
  bool emphasises(ReceiptRow row) => any((rule) => rule.matches(row));
}

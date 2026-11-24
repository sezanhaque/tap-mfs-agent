import 'package:flutter_test/flutter_test.dart';
import 'package:agentapp/receipt_kit/core/receipt/receipt_data.dart';
import 'package:agentapp/receipt_kit/core/receipt/receipt_emphasis.dart';
import 'package:agentapp/receipt_kit/core/receipt/receipt_request.dart';

void main() {
  group('ReceiptRow.displayValue', () {
    test('shows the value', () {
      expect(
        const ReceiptRow(label: 'a', value: '248.00').displayValue,
        '248.00',
      );
    });

    test('shows a dash for an empty or blank value', () {
      expect(const ReceiptRow(label: 'a', value: '').displayValue, '-');
      expect(const ReceiptRow(label: 'a', value: '   ').displayValue, '-');
    });
  });

  group('ReceiptData', () {
    test('hasLogo is false for null or blank', () {
      expect(const ReceiptData(sections: []).hasLogo, isFalse);
      expect(const ReceiptData(sections: [], logoUrl: ' ').hasLogo, isFalse);
      expect(
        const ReceiptData(sections: [], logoUrl: 'https://x/y.png').hasLogo,
        isTrue,
      );
    });
  });

  test('ReceiptRequest.cacheKey combines id and the untouched type', () {
    const request = ReceiptRequest(
      transactionId: 'ABC',
      transactionType: 'Fund Transfer To Bank ',
    );
    expect(request.cacheKey, 'ABC|Fund Transfer To Bank ');
  });

  group('ReceiptEmphasisRule', () {
    const rules = defaultReceiptEmphasisRules;

    test('token matches as a case-insensitive substring of the label', () {
      expect(
        rules.emphasises(const ReceiptRow(label: 'Token', value: '')),
        isTrue,
      );
      expect(
        rules.emphasises(
          const ReceiptRow(label: 'Prepaid TOKEN No.', value: ''),
        ),
        isTrue,
      );
    });

    test('other labels and values do not match', () {
      expect(
        rules.emphasises(const ReceiptRow(label: 'Amount', value: 'token')),
        isFalse,
      );
    });

    test('an empty fragment never matches', () {
      const rule = LabelContainsRule(['']);
      expect(
        rule.matches(const ReceiptRow(label: 'anything', value: '')),
        isFalse,
      );
    });
  });
}

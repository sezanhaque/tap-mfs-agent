import 'package:agentapp/receipt_kit/core/receipt/receipt.dart';
import 'package:flutter_test/flutter_test.dart';

GenericReceipt _receipt({String name = '', String number = ''}) =>
    GenericReceipt(
      title: 'Cash Out',
      partyName: name,
      partyNumber: number,
      rows: const [ReceiptRow(label: 'Amount', value: '100')],
      txIdLabel: 'Transaction ID',
      txId: 'TX1',
    );

void main() {
  test('a named party shows its name and number', () {
    final r = _receipt(name: 'Rahim', number: '01711');
    expect(r.hasParty, isTrue);
    expect(r.displayName, 'Rahim');
    expect(r.displayNumber, '01711');
  });

  test('a party known by number only shows it once, as the name', () {
    final r = _receipt(name: '  ', number: '01711');
    expect(r.hasParty, isTrue);
    expect(r.displayName, '01711');
    expect(r.displayNumber, '');
  });

  test('no name and no number is no party', () {
    expect(_receipt().hasParty, isFalse);
    expect(_receipt(name: ' ', number: ' ').hasParty, isFalse);
  });

  test('is value-equal', () {
    expect(_receipt(name: 'A'), _receipt(name: 'A'));
    expect(_receipt(name: 'A'), isNot(_receipt(name: 'B')));
  });
}

import 'package:agentapp/receipt_kit/core/receipt/receipt.dart';
import 'package:agentapp/src/features/statement/domain/entities/statement_item.dart';
import 'package:agentapp/src/features/statement/domain/statement_detail_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

const _labels = StatementDetailLabels(
  name: 'Name',
  time: 'Time',
  amount: 'Amount',
  number: 'Number',
  transactionId: 'Transaction ID',
);

StatementItem _item({
  String action = 'CREDIT',
  String senderName = 'Sender',
  String senderNumber = '8801711111111',
  String receiverName = 'Receiver',
  String receiverNumber = '8801822222222',
  String date = '2024-03-15T15:05:00',
  String txCode = 'TX1',
  String type = 'CASHOUT',
  double amount = 1234.5,
}) => StatementItem(
  transactionType: type,
  senderName: senderName,
  senderNumber: senderNumber,
  receiverName: receiverName,
  receiverNumber: receiverNumber,
  amount: amount,
  transactionDate: date,
  txCode: txCode,
  actionType: action,
);

List<ReceiptRow> _details(StatementItem i) =>
    mapStatementDetails(i, labels: _labels);

GenericReceipt _generic(StatementItem i) => mapStatementGenericReceipt(
  i,
  labels: _labels,
  fallbackTitle: 'Transaction',
);

String _value(List<ReceiptRow> rows, String label) =>
    rows.singleWhere((r) => r.label == label).value;

void main() {
  group('displayMsisdn', () {
    test('drops the 88 of an 880 number', () {
      expect(displayMsisdn('8801687407370'), '01687407370');
      expect(displayMsisdn(' 8801687407370 '), '01687407370');
    });
    test('leaves anything else alone', () {
      expect(displayMsisdn('01687407370'), '01687407370');
      expect(displayMsisdn('1234'), '1234');
      expect(displayMsisdn('880'), '880');
      expect(displayMsisdn(''), '');
      expect(displayMsisdn('   '), '');
    });
  });

  group('mapStatementDetails', () {
    test('rows come in sheet order with the given labels', () {
      expect(_details(_item()).map((r) => r.label), [
        'Name',
        'Time',
        'Amount',
        'Number',
        'Transaction ID',
      ]);
    });

    test('credit shows the sender, plain amount', () {
      final rows = _details(_item());
      expect(_value(rows, 'Name'), 'Sender');
      expect(_value(rows, 'Number'), '01711111111');
      expect(_value(rows, 'Amount'), '৳ 1234.50');
      expect(_value(rows, 'Transaction ID'), 'TX1');
    });

    test('debit shows the receiver and a "- " amount', () {
      final rows = _details(_item(action: 'DEBIT'));
      expect(_value(rows, 'Name'), 'Receiver');
      expect(_value(rows, 'Number'), '01822222222');
      expect(_value(rows, 'Amount'), '- ৳ 1234.50');
    });

    test('unknown direction shows the receiver, plain amount', () {
      final rows = _details(_item(action: 'WHAT'));
      expect(_value(rows, 'Name'), 'Receiver');
      expect(_value(rows, 'Amount'), '৳ 1234.50');
    });

    test('a nameless party shows the number without the 88 as the name', () {
      final rows = _details(_item(senderName: '  '));
      expect(_value(rows, 'Name'), '01711111111');
      expect(_value(rows, 'Number'), '01711111111');
    });

    test('a party with neither name nor number shows dashes', () {
      final rows = _details(_item(senderName: '', senderNumber: ''));
      expect(_value(rows, 'Name'), '-');
      expect(_value(rows, 'Number'), '-');
    });

    test('formats the date', () {
      expect(_value(_details(_item()), 'Time'), '15 Mar 2024, 03:05 PM');
    });

    test('a Z suffix is shown as written, not converted to local time', () {
      expect(
        _value(_details(_item(date: '2024-03-15T15:05:00Z')), 'Time'),
        '15 Mar 2024, 03:05 PM',
      );
    });

    test('shows an unparseable date raw and a blank one as -', () {
      expect(_value(_details(_item(date: 'yesterday')), 'Time'), 'yesterday');
      expect(_value(_details(_item(date: '  ')), 'Time'), '-');
    });

    test('a blank transaction ID shows -', () {
      expect(_value(_details(_item(txCode: '')), 'Transaction ID'), '-');
    });
  });

  group('mapStatementGenericReceipt', () {
    test('carries title, party, Time and Amount rows, and the tx id', () {
      final r = _generic(_item());
      expect(r.title, 'CASHOUT');
      expect(r.partyName, 'Sender');
      expect(r.partyNumber, '01711111111');
      expect(r.rows, const [
        ReceiptRow(label: 'Time', value: '15 Mar 2024, 03:05 PM'),
        ReceiptRow(label: 'Amount', value: '৳ 1234.50'),
      ]);
      expect(r.txIdLabel, 'Transaction ID');
      expect(r.txId, 'TX1');
    });

    test('a debit amount has no sign', () {
      final r = _generic(_item(action: 'DEBIT'));
      expect(r.partyName, 'Receiver');
      expect(r.rows.last.value, '৳ 1234.50');
    });

    test('a blank type uses the fallback title', () {
      expect(_generic(_item(type: ' ')).title, 'Transaction');
    });

    test('a nameless party keeps the number only', () {
      final r = _generic(_item(senderName: ''));
      expect(r.partyName, '');
      expect(r.displayName, '01711111111');
      expect(r.displayNumber, '');
    });

    test('no party at all', () {
      final r = _generic(_item(senderName: '', senderNumber: ''));
      expect(r.hasParty, isFalse);
    });

    test('date edge cases and blank tx id', () {
      expect(_generic(_item(date: 'soon')).rows.first.value, 'soon');
      expect(_generic(_item(date: '')).rows.first.value, '-');
      expect(_generic(_item(txCode: '')).txId, '');
    });
  });
}

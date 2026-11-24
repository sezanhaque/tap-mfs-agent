import 'package:agentapp/src/features/statement/domain/entities/statement_item.dart';
import 'package:flutter_test/flutter_test.dart';

StatementItem _item(String action) => StatementItem(
  transactionType: 'CASHOUT',
  senderName: 'Sender',
  senderNumber: '8801711111111',
  receiverName: 'Receiver',
  receiverNumber: '8801822222222',
  amount: 10,
  transactionDate: '',
  txCode: 'T1',
  actionType: action,
);

void main() {
  group('StatementActionType.parse', () {
    test('is case-insensitive and trims', () {
      expect(StatementActionType.parse(' credit '), StatementActionType.credit);
      expect(StatementActionType.parse('DEBIT'), StatementActionType.debit);
    });
    test('anything else is unknown', () {
      expect(StatementActionType.parse(null), StatementActionType.unknown);
      expect(StatementActionType.parse('REFUND'), StatementActionType.unknown);
    });
  });

  group('counterparty', () {
    test('credit shows the sender', () {
      final i = _item('CREDIT');
      expect(i.isCredit, isTrue);
      expect(i.counterpartyName, 'Sender');
      expect(i.counterpartyNumber, '8801711111111');
    });
    test('debit shows the receiver', () {
      final i = _item('DEBIT');
      expect(i.isDebit, isTrue);
      expect(i.counterpartyName, 'Receiver');
    });
    test('unknown falls back to the receiver', () {
      expect(_item('X').counterpartyName, 'Receiver');
    });
    test('displayName falls back to the number when the name is blank', () {
      const i = StatementItem(
        transactionType: 't',
        receiverName: '  ',
        receiverNumber: '8801822222222',
        amount: 0,
        transactionDate: '',
        txCode: '',
        actionType: 'DEBIT',
      );
      expect(i.displayName, '8801822222222');
    });
  });

  test('is value-equal', () {
    expect(_item('DEBIT'), _item('DEBIT'));
    expect(_item('DEBIT'), isNot(_item('CREDIT')));
  });
}

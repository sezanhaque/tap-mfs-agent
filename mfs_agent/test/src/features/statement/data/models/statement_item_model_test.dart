import 'package:agentapp/src/features/statement/data/models/statement_item_model.dart';
import 'package:agentapp/src/features/statement/domain/entities/statement_item.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _row([Map<String, dynamic> over = const {}]) => {
  'transactionType': 'CASHOUT',
  'amount': 100.5,
  'transactionDate': '2024-03-15T12:00:00',
  'txCode': 'TX1',
  'senderNumber': '8801711111111',
  'receiverNumber': '8801822222222',
  'senderName': 'Sender',
  'receiverName': 'Receiver',
  'actionType': 'CREDIT',
  ...over,
};

StatementItem _parse(
  Map<String, dynamic> json, {
  bool Function(String) isListed = _never,
}) => StatementItemModel.fromJson(json).toEntity(isListed);

bool _never(String _) => false;
bool _always(String _) => true;

void main() {
  test('maps every field', () {
    expect(
      _parse(_row()),
      const StatementItem(
        transactionType: 'CASHOUT',
        amount: 100.5,
        transactionDate: '2024-03-15T12:00:00',
        txCode: 'TX1',
        senderNumber: '8801711111111',
        receiverNumber: '8801822222222',
        senderName: 'Sender',
        receiverName: 'Receiver',
        actionType: 'CREDIT',
      ),
    );
  });

  group('amount', () {
    test('accepts int, double and numeric string', () {
      expect(_parse(_row({'amount': 100})).amount, 100.0);
      expect(_parse(_row({'amount': 1.25})).amount, 1.25);
      expect(_parse(_row({'amount': ' 7.5 '})).amount, 7.5);
    });
    test('unparseable or missing becomes 0', () {
      expect(_parse(_row({'amount': 'abc'})).amount, 0);
      expect(_parse(_row({'amount': null})).amount, 0);
      expect(_parse(_row({'amount': true})).amount, 0);
    });
    test('a non-finite number or numeric string becomes 0', () {
      for (final bad in <Object>[
        'NaN',
        'Infinity',
        '-Infinity',
        '1e999',
        double.nan,
        double.infinity,
      ]) {
        expect(_parse(_row({'amount': bad})).amount, 0, reason: '$bad');
      }
    });
  });

  group('msisdn fields', () {
    test('int becomes a plain string', () {
      final i = _parse(_row({'senderNumber': 8801711111111}));
      expect(i.senderNumber, '8801711111111');
    });
    test('double has no exponent and no .0', () {
      final i = _parse(_row({'receiverNumber': 8801711111111.0}));
      expect(i.receiverNumber, '8801711111111');
    });
    test('string is kept, null becomes empty', () {
      expect(_parse(_row({'senderNumber': '0171'})).senderNumber, '0171');
      expect(_parse(_row({'senderNumber': null})).senderNumber, '');
    });
  });

  test('missing or null text fields become empty strings', () {
    final i = _parse({'amount': 5});
    expect(i.transactionType, '');
    expect(i.senderName, '');
    expect(i.receiverName, '');
    expect(i.transactionDate, '');
    expect(i.txCode, '');
    expect(i.actionType, '');
    expect(_parse(_row({'txCode': 42})).txCode, '42');
  });

  group('isDownloadable', () {
    test('a wire bool wins over the allowlist', () {
      expect(
        _parse(_row({'isDownloadable': true}), isListed: _never).isDownloadable,
        isTrue,
      );
      expect(
        _parse(
          _row({'isDownloadable': false}),
          isListed: _always,
        ).isDownloadable,
        isFalse,
      );
    });
    test('absent flag falls back to the allowlist', () {
      expect(_parse(_row(), isListed: _always).isDownloadable, isTrue);
      expect(_parse(_row(), isListed: _never).isDownloadable, isFalse);
    });
    test('a non-bool flag falls back to the allowlist', () {
      for (final bad in <Object?>['true', 1, null]) {
        expect(
          _parse(
            _row({'isDownloadable': bad}),
            isListed: _always,
          ).isDownloadable,
          isTrue,
        );
      }
    });
    test('the allowlist sees the untouched transaction type', () {
      String? seen;
      _parse(
        _row({'transactionType': ' CASHOUT '}),
        isListed: (t) {
          seen = t;
          return true;
        },
      );
      expect(seen, ' CASHOUT ');
    });
    test('is false for a blank txCode whatever else says', () {
      for (final code in <Object?>['', '   ', null]) {
        expect(
          _parse(_row({'txCode': code, 'isDownloadable': true})).isDownloadable,
          isFalse,
        );
        expect(
          _parse(_row({'txCode': code}), isListed: _always).isDownloadable,
          isFalse,
        );
      }
    });
  });
}

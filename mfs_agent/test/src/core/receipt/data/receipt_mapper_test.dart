import 'dart:convert';
import 'dart:io';

import 'package:agentapp/src/core/receipt/data/models/receipt_details_response_data_model.dart';
import 'package:agentapp/src/core/receipt/data/receipt_mapper.dart';
import 'package:agentapp/receipt_kit/core/receipt/receipt.dart';
import 'package:flutter_test/flutter_test.dart';

ReceiptDetailsResponseDataModel _parse(Map<String, dynamic> json) =>
    ReceiptDetailsResponseDataModel.fromJson(json);

Map<String, dynamic> _section(String title, List<Map<String, dynamic>> rows) =>
    {'title': title, 'billDetails': rows};

void main() {
  group('D1 DPDCPR fixture', () {
    late ReceiptData data;

    setUp(() {
      final json =
          jsonDecode(
                File(
                  'test/fixtures/receipt/dpdcpr_receipt_download.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>;
      data = toReceiptData(_parse(json));
    });

    test('three sections with the expected row counts', () {
      expect(data.sections.map((s) => s.title), [
        'Billing Information',
        'Electricity Cost Breakdown',
        'Payment Information',
      ]);
      expect(data.sections.map((s) => s.rows.length), [4, 7, 6]);
    });

    test('first and last rows and logo', () {
      expect(data.sections.first.rows.first.label, 'Organization Name');
      expect(data.sections.first.rows.first.value, 'DPDC Prepaid');
      final last = data.sections.last.rows.last;
      expect(last.label, 'Token');
      expect(last.value, '8130_2957_4416_0782_9563');
      expect(data.logoUrl, 'https://api.tapbd.com/images/biller-icon/DPDC.png');
    });

    test('Token row is emphasised, Organization Name is not', () {
      const rules = defaultReceiptEmphasisRules;
      expect(rules.emphasises(data.sections.last.rows.last), isTrue);
      expect(rules.emphasises(data.sections.first.rows.first), isFalse);
    });
  });

  group('D2 mapper semantics', () {
    final row = {'label': 'A', 'value': 'B'};

    test('null and blank logo -> null logoUrl', () {
      expect(
        toReceiptData(_parse({'logo': null, 'billingData': []})).logoUrl,
        isNull,
      );
      expect(
        toReceiptData(_parse({'logo': '  ', 'billingData': []})).logoUrl,
        isNull,
      );
    });

    test('section with empty billDetails is dropped', () {
      final data = toReceiptData(
        _parse({
          'billingData': [
            _section('Empty', []),
            _section('Kept', [row]),
          ],
        }),
      );
      expect(data.sections.map((s) => s.title), ['Kept']);
    });

    test('billingData missing -> data.isEmpty', () {
      expect(toReceiptData(_parse({'responseCode': '000'})).isEmpty, isTrue);
    });

    test('section title null -> empty string', () {
      final data = toReceiptData(
        _parse({
          'billingData': [
            {
              'title': null,
              'billDetails': [row],
            },
          ],
        }),
      );
      expect(data.sections.single.title, '');
    });

    test('empty-string value -> displayValue dash', () {
      final data = toReceiptData(
        _parse({
          'billingData': [
            _section('S', [
              {'label': 'A', 'value': ''},
            ]),
          ],
        }),
      );
      expect(data.sections.single.rows.single.value, '');
      expect(data.sections.single.rows.single.displayValue, '-');
    });

    test('JSON null / missing label+value render as dash', () {
      final data = toReceiptData(
        _parse({
          'billingData': [
            _section('S', [
              {'label': null, 'value': null},
              {'label': 'A'},
              <String, dynamic>{},
            ]),
          ],
        }),
      );
      final rows = data.sections.single.rows;
      expect(rows.map((r) => r.value), ['', '', '']);
      expect(rows.map((r) => r.displayValue), ['-', '-', '-']);
      expect(rows[1].label, 'A');
    });

    test('whitespace-only value -> displayValue dash', () {
      final data = toReceiptData(
        _parse({
          'billingData': [
            _section('S', [
              {'label': 'A', 'value': '   '},
            ]),
          ],
        }),
      );
      expect(data.sections.single.rows.single.displayValue, '-');
    });

    test('billDetails missing or null does not throw; section is dropped', () {
      final data = toReceiptData(
        _parse({
          'billingData': [
            {'title': 'NoKey'},
            {'title': 'NullKey', 'billDetails': null},
            _section('Kept', [row]),
          ],
        }),
      );
      expect(data.sections.map((s) => s.title), ['Kept']);
    });
  });

  group('isReceiptErrorResponse', () {
    bool check({String? type, String? code}) => isReceiptErrorResponse(
      _parse({'responseType': type, 'responseCode': code}),
    );

    test('true for ERROR type, 501 and 101', () {
      expect(check(type: 'ERROR'), isTrue);
      expect(check(code: '501'), isTrue);
      expect(check(code: '101'), isTrue);
    });

    test('false for 000 and 999', () {
      expect(check(type: 'success', code: '000'), isFalse);
      expect(check(code: '999'), isFalse);
    });
  });
}

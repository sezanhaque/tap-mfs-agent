import 'package:agentapp/src/core/receipt/data/models/bill_details_model.dart';
import 'package:agentapp/src/core/receipt/data/models/billing_data_model.dart';
import 'package:agentapp/src/core/receipt/data/models/receipt_details_response_data_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BillDetailsModel', () {
    test('reads label and value', () {
      final m = BillDetailsModel.fromJson({'label': 'L', 'value': 'V'});
      expect(m.label, 'L');
      expect(m.value, 'V');
    });
    test('missing and null stay null', () {
      final m = BillDetailsModel.fromJson({'label': null});
      expect(m.label, isNull);
      expect(m.value, isNull);
    });
    test('toJson round-trips', () {
      expect(BillDetailsModel.fromJson({'label': 'L', 'value': 'V'}).toJson(), {
        'label': 'L',
        'value': 'V',
      });
    });
  });

  group('BillingDataModel', () {
    test('reads title and rows', () {
      final m = BillingDataModel.fromJson({
        'title': 'T',
        'billDetails': [
          {'label': 'L', 'value': 'V'},
        ],
      });
      expect(m.title, 'T');
      expect(m.billDetails!.single.label, 'L');
    });
    test('missing or null billDetails becomes empty, title stays null', () {
      for (final json in <Map<String, dynamic>>[
        {},
        {'billDetails': null},
      ]) {
        final m = BillingDataModel.fromJson(json);
        expect(m.billDetails, isEmpty);
        expect(m.title, isNull);
      }
    });
    test('toJson nests the rows as maps', () {
      final json = BillingDataModel.fromJson({
        'title': 'T',
        'billDetails': [
          {'label': 'L', 'value': 'V'},
        ],
      }).toJson();
      expect(json, {
        'title': 'T',
        'billDetails': [
          {'label': 'L', 'value': 'V'},
        ],
      });
    });
  });

  group('ReceiptDetailsResponseDataModel', () {
    test('reads every field', () {
      final m = ReceiptDetailsResponseDataModel.fromJson({
        'responseCode': '000',
        'responseType': 'success',
        'responseMessage': 'ok',
        'logo': 'http://x/l.png',
        'billingData': [
          {'title': 'T', 'billDetails': []},
        ],
      });
      expect(m.responseCode, '000');
      expect(m.responseType, 'success');
      expect(m.responseMessage, 'ok');
      expect(m.logo, 'http://x/l.png');
      expect(m.billingData!.single.title, 'T');
    });
    test('missing or null billingData becomes empty', () {
      for (final json in <Map<String, dynamic>>[
        {},
        {'billingData': null},
      ]) {
        expect(
          ReceiptDetailsResponseDataModel.fromJson(json).billingData,
          isEmpty,
        );
      }
    });
    test('missing or null logo becomes an empty string', () {
      for (final json in <Map<String, dynamic>>[
        {},
        {'logo': null},
      ]) {
        expect(ReceiptDetailsResponseDataModel.fromJson(json).logo, '');
      }
    });
    test('the response fields stay null when absent', () {
      final m = ReceiptDetailsResponseDataModel.fromJson({});
      expect(m.responseCode, isNull);
      expect(m.responseType, isNull);
      expect(m.responseMessage, isNull);
    });
    test('toJson nests sections and rows as maps', () {
      final json = ReceiptDetailsResponseDataModel.fromJson({
        'responseCode': '000',
        'billingData': [
          {
            'title': 'T',
            'billDetails': [
              {'label': 'L', 'value': 'V'},
            ],
          },
        ],
      }).toJson();
      expect(json['billingData'], [
        {
          'title': 'T',
          'billDetails': [
            {'label': 'L', 'value': 'V'},
          ],
        },
      ]);
      expect(json['logo'], '');
    });
  });
}

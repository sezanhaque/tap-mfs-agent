import 'dart:convert';

import 'package:agentapp/data/model/body/dso_number_request_param.dart';
import 'package:agentapp/data/model/body/nid_charge_request_param.dart';
import 'package:agentapp/data/model/body/user_type_request_param.dart';
import 'package:flutter_test/flutter_test.dart';

/// Contract tests for the typed GET query payloads.
///
/// These models replaced hand-built query strings, and the middleware decrypts
/// `data` and reads it as that same param map — so the KEY NAMES and the JSON
/// TYPES are the contract. A rename here is a silent server-side breakage that
/// no compile error would catch, hence these assertions.
///
/// The encryption plumbing itself (single `data` param, plaintext params
/// dropped, fail-closed) is covered by `payload_encryption_interceptor_test`.
void main() {
  group('NidChargeRequestParam', () {
    test('emits the legacy /nid_fee_amount query keys', () {
      const NidChargeRequestParam param = NidChargeRequestParam(
        nidNo: '1234567890',
        correctionType: 3,
        serviceType: 1,
      );

      expect(param.toJson(), {
        'nidNo': '1234567890',
        'correctionType': 3,
        'serviceType': 1,
      });
    });

    test('numeric params stay JSON numbers, not stringified query values', () {
      const NidChargeRequestParam param = NidChargeRequestParam(
        nidNo: '1234567890',
        correctionType: 3,
        serviceType: 1,
      );

      final String json = jsonEncode(param.toJson());
      expect(json, contains('"correctionType":3'));
      expect(json, contains('"serviceType":1'));
      expect(json, isNot(contains('"3"')));

      final Map<String, dynamic> decoded = jsonDecode(json);
      expect(decoded['correctionType'], isA<int>());
      expect(decoded['serviceType'], isA<int>());
    });
  });

  group('DsoNumberRequestParam', () {
    test('keeps the capitalised UserNumber key the endpoint expects', () {
      const DsoNumberRequestParam param = DsoNumberRequestParam(
        userNumber: '8801700000000',
      );

      expect(param.toJson(), {'UserNumber': '8801700000000'});
    });
  });

  group('UserTypeRequestParam', () {
    test('emits the legacy /user_type query key', () {
      const UserTypeRequestParam param = UserTypeRequestParam(
        userNumber: '01700000000',
      );

      expect(param.toJson(), {'userNumber': '01700000000'});
    });
  });
}

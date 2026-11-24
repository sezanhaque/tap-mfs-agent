import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every `'key'.tr` / `'key'.trArgs` in the adapter defaults, launcher and
/// statement screens must exist in both language files.
void main() {
  Map<String, dynamic> load(String lang) =>
      jsonDecode(File('assets/language/$lang.json').readAsStringSync())
          as Map<String, dynamic>;

  final keys = {
    for (final file in [
      'lib/src/shared/helpers/agent_generic_receipt_defaults.dart',
      'lib/src/shared/helpers/agent_receipt_defaults.dart',
      'lib/src/shared/helpers/agent_receipt_launcher.dart',
      'lib/src/shared/helpers/agent_receipt_listener.dart',
      'lib/src/features/statement/presentation/screens/statement_screen.dart',
      'lib/src/features/statement/presentation/widgets/mini_statement_tile.dart',
      'lib/src/features/statement/presentation/widgets/statement_detail_sheet.dart',
      'lib/src/features/statement/presentation/widgets/manual_receipt_form.dart',
    ])
      for (final match in RegExp(
        r"'([a-z0-9_]+)'\.tr(Args)?\b",
      ).allMatches(File(file).readAsStringSync()))
        match.group(1)!,
  };

  test('the adapter uses translated keys', () {
    expect(
      keys,
      containsAll([
        'money_receipt',
        'printer_cancel',
        'back',
        'something_went_wrong',
      ]),
    );
  });

  for (final lang in ['en', 'bn']) {
    test('$lang.json has every adapter key', () {
      final json = load(lang);
      expect(keys.where((k) => !json.containsKey(k)), isEmpty);
    });
  }

  test('printer_printing_to keeps its %s placeholder in both files', () {
    for (final lang in ['en', 'bn']) {
      expect(load(lang)['printer_printing_to'], contains('%s'));
    }
  });

  test('receipt_share_text keeps its four %s placeholders in both files', () {
    for (final lang in ['en', 'bn']) {
      expect(
        '%s'.allMatches('${load(lang)['receipt_share_text']}'),
        hasLength(4),
        reason: lang,
      );
    }
  });

  test('transaction_id_copied is translated', () {
    expect(
      load('bn')['transaction_id_copied'],
      isNot(load('en')['transaction_id_copied']),
    );
  });

  test('en.json has share_text', () {
    expect(load('en'), contains('share_text'));
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:agentapp/receipt_kit/core/printer/print_document.dart';
import 'package:agentapp/receipt_kit/core/receipt/receipt_data.dart';
import 'package:agentapp/receipt_kit/receipt/app_receipt_branding_config.dart';
import 'package:agentapp/receipt_kit/receipt_printing/default_receipt_print_template.dart';
import 'package:agentapp/receipt_kit/ui/kit_visual.dart';

const _tapLogo = 'assets/image/tap_logo_old.png';
const _paidStamp = 'assets/image/paid_logo.png';

const _branding = ReceiptBrandingConfig(
  title: ReceiptBrandingConfig.defaultTitle,
  footerText: ReceiptBrandingConfig.defaultFooterText,
  ussdCode: '*733#',
  tapLogo: KitVisual.asset(path: _tapLogo, size: 56),
  paidStamp: KitVisual.asset(path: _paidStamp, size: 56),
);

const _data = ReceiptData(
  logoUrl: 'https://api.tapbd.com/images/biller-icon/DESCO.png',
  sections: [
    ReceiptSection(
      title: 'Prepaid',
      rows: [
        ReceiptRow(label: 'Customer', value: 'A'),
        ReceiptRow(label: 'Token No.', value: '1234'),
        ReceiptRow(label: 'Empty', value: ''),
      ],
    ),
    ReceiptSection(
      title: 'Payment',
      rows: [ReceiptRow(label: 'Paid', value: '248.00')],
    ),
  ],
);

void main() {
  test(
    'follows the agent slip: logo band, title, rules per section, footer, PAID, USSD',
    () {
      final blocks = const DefaultReceiptPrintTemplate()
          .build(_data, _branding)
          .blocks;

      final band = blocks.first as PrintImageRow;
      expect(
        band.left,
        const PrintNetworkImage(
          'https://api.tapbd.com/images/biller-icon/DESCO.png',
        ),
      );
      expect(band.right, const PrintAssetImage(_tapLogo));
      expect(band.boxDots, 72);

      final texts = blocks.whereType<PrintText>().toList();
      expect(texts.first.text, 'Money Receipt');
      expect(texts.first.scale, PrintTextScale.xlarge);
      expect(texts.first.bold, isTrue);
      expect(texts.first.align, PrintAlign.center);

      final rules = blocks.whereType<PrintRule>().toList();
      // Two dashed rules per section (above and below its title), one closing.
      expect(rules.length, 2 * 2 + 1);
      expect(rules.every((r) => r.style == PrintRuleStyle.dashed), isTrue);
      expect(blocks.whereType<PrintBox>(), isEmpty);

      // Order: rule → section title → rule → rows.
      final ruleIndex = blocks.indexOf(rules.first);
      expect(blocks[ruleIndex + 2], const PrintText('Prepaid', bold: true));
      expect(blocks[ruleIndex + 4], isA<PrintRule>());
      expect(blocks[ruleIndex + 6], isA<PrintKeyValue>());

      final tail = texts.sublist(texts.length - 3);
      expect(tail[0].text, ReceiptBrandingConfig.defaultFooterText);
      expect(tail[0].scale, PrintTextScale.small);
      expect(tail[1].text, '*** PAID ***');
      expect(tail[1].bold, isTrue);
      expect(tail[2].text, '*733#');
      expect(tail[2].scale, PrintTextScale.large);
      expect(blocks.whereType<PrintImage>(), isEmpty);
    },
  );

  test(
    'values flush right; token rows gather at the bottom of the last section',
    () {
      final rows = const DefaultReceiptPrintTemplate()
          .build(_data, _branding)
          .blocks
          .whereType<PrintKeyValue>()
          .toList();

      expect(rows.every((r) => r.valueAlign == PrintAlign.right), isTrue);
      expect(rows.map((r) => r.label), [
        'Customer',
        'Empty',
        'Paid',
        'Token No.',
      ]);
      expect(rows[1].value, '-');
      expect(rows.sublist(0, 3).every((r) => r.emphasis == null), isTrue);
      final token = rows.last.emphasis!;
      expect(token.scale, PrintTextScale.large);
      expect(token.ruleAbove, PrintRuleStyle.dashed);
      expect(token.ruleBelow, isNull);
    },
  );

  test(
    'several token rows keep their order; a token-only section is dropped',
    () {
      const data = ReceiptData(
        sections: [
          ReceiptSection(
            title: 'Tokens',
            rows: [
              ReceiptRow(label: 'Token 1', value: 'a'),
              ReceiptRow(label: 'Token 2', value: 'b'),
            ],
          ),
          ReceiptSection(
            title: 'Bill',
            rows: [
              ReceiptRow(label: 'Amount', value: '1'),
              ReceiptRow(label: 'Token 3', value: 'c'),
            ],
          ),
        ],
      );
      final blocks = const DefaultReceiptPrintTemplate()
          .build(data, _branding)
          .blocks;
      final titles = blocks
          .whereType<PrintText>()
          .where((t) => t.bold && t.scale == PrintTextScale.normal)
          .map((t) => t.text);
      expect(titles, isNot(contains('Tokens')));
      expect(titles, contains('Bill'));

      final rows = blocks.whereType<PrintKeyValue>().toList();
      expect(rows.map((r) => r.label), [
        'Amount',
        'Token 1',
        'Token 2',
        'Token 3',
      ]);
      expect(rows[1].emphasis!.ruleAbove, PrintRuleStyle.dashed);
      expect(rows[2].emphasis!.ruleAbove, isNull);
      expect(rows[3].emphasis!.ruleAbove, isNull);
      expect(
        rows.sublist(1).every((r) => r.emphasis!.ruleBelow == null),
        isTrue,
      );
      // The block is followed by the closing rule, then the footer.
      final last = blocks.lastIndexWhere((b) => b is PrintKeyValue);
      final closing = blocks.indexWhere((b) => b is PrintRule, last);
      expect(closing, greaterThan(last));
      expect(blocks.sublist(closing + 1).whereType<PrintRule>(), isEmpty);
    },
  );

  test(
    'no service logo leaves the left slot empty; no stamp drops PAID; no USSD drops the code',
    () {
      const branding = ReceiptBrandingConfig(
        title: 't',
        footerText: 'f',
        ussdCode: '',
        tapLogo: KitVisual.asset(path: _tapLogo, size: 56),
        paidStamp: KitVisual.asset(path: _paidStamp, size: 56),
        showStamp: false,
      );
      final blocks = const DefaultReceiptPrintTemplate()
          .build(const ReceiptData(sections: []), branding)
          .blocks;
      final band = blocks.first as PrintImageRow;
      expect(band.left, isNull);
      expect(band.right, isNotNull);
      expect(blocks.whereType<PrintRule>(), isEmpty);
      final texts = blocks.whereType<PrintText>().map((t) => t.text).toList();
      expect(texts, ['t', 'f']);
    },
  );
}

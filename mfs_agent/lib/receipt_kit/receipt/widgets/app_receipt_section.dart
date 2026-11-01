import 'package:flutter/material.dart';

import '../../core/receipt/receipt_data.dart';
import 'app_dashed_box.dart';
import 'receipt_paper_palette.dart';

/// One titled block: bold title, then a dashed rounded box whose rows are
/// split by a vertical dashed divider — bold label left, value right.
class AppReceiptSection extends StatelessWidget {
  const AppReceiptSection({required this.section, super.key});

  final ReceiptSection section;

  static const double _boxPadH = 12;
  static const double _boxPadV = 6;
  static const double _rowPadV = 4;
  static const double _colGap = 8;
  static const double _titleGap = 8;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final labelStyle = textTheme.bodyMedium?.copyWith(
      color: ReceiptPaperPalette.ink,
      fontWeight: FontWeight.w700,
    );
    final valueStyle = textTheme.bodyMedium?.copyWith(
      color: ReceiptPaperPalette.value,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          section.title,
          style: textTheme.titleSmall?.copyWith(
            color: ReceiptPaperPalette.ink,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: _titleGap),
        AppDashedBox(
          color: ReceiptPaperPalette.dash,
          dividerFraction: 0.5,
          dividerInset: _boxPadV,
          padding: const EdgeInsets.symmetric(
            horizontal: _boxPadH,
            vertical: _boxPadV,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final row in section.rows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: _rowPadV),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: _colGap),
                          child: Text(row.label, style: labelStyle),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: _colGap),
                          child: Text(row.displayValue, style: valueStyle),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

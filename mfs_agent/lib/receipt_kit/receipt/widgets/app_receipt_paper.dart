import 'package:flutter/material.dart';

import '../../core/receipt/receipt_data.dart';
import '../../ui/kit_visual_view.dart';
import '../app_receipt_branding_config.dart';
import 'app_receipt_header.dart';
import 'app_receipt_section.dart';
import 'receipt_paper_palette.dart';

/// The receipt itself — what gets captured, saved and shared. Header logos,
/// title, one dashed box per section, footer line, PAID stamp, USSD code.
///
/// Text scale is pinned to 1.0 and the colours are the paper's own
/// ([ReceiptPaperPalette]), so the picture is identical under a large system
/// font and in dark mode (§4.5, edge case 7). A plain `Column`, never a lazy
/// list: the whole height has to paint for the capture even when the paper
/// scrolls (§5.1).
class AppReceiptPaper extends StatelessWidget {
  const AppReceiptPaper({
    required this.data,
    required this.branding,
    super.key,
    this.padding = const EdgeInsets.all(16),
  });

  final ReceiptData data;
  final ReceiptBrandingConfig branding;
  final EdgeInsetsGeometry padding;

  static const double logoBox = 56;
  static const double _stampWidth = 96;
  static const double _gap = 12;
  static const double _sectionGap = 16;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: ColoredBox(
        color: ReceiptPaperPalette.paper,
        child: Padding(
          padding: padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppReceiptHeader(
                logoUrl: data.logoUrl,
                tapLogo: branding.tapLogo,
                logoBox: logoBox,
              ),
              const SizedBox(height: _gap),
              Text(
                branding.title,
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(
                  color: ReceiptPaperPalette.ink,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: _gap),
              for (final section in data.sections) ...[
                AppReceiptSection(section: section),
                const SizedBox(height: _sectionGap),
              ],
              Text(
                branding.footerText,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: ReceiptPaperPalette.muted,
                ),
              ),
              if (branding.showStamp) ...[
                const SizedBox(height: _gap),
                Center(
                  child: SizedBox(
                    width: _stampWidth,
                    child: KitVisualView(visual: branding.paidStamp),
                  ),
                ),
              ],
              if (branding.ussdCode.isNotEmpty) ...[
                const SizedBox(height: _gap),
                Text(
                  branding.ussdCode,
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium?.copyWith(
                    color: ReceiptPaperPalette.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

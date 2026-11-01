import '../core/printer/print_document.dart';
import '../core/receipt/receipt_data.dart';
import '../core/receipt/receipt_emphasis.dart';
import '../receipt/app_receipt_branding_config.dart';
import '../ui/kit_visual.dart';
import 'receipt_print_template.dart';

/// Tap Agent's slip, block for block (`ThermalPrinterService._buildReceipt`):
///
/// ```
/// [service logo]                 [TAP logo]      ← one band, 72-dot boxes
///              Money Receipt                      ← large, bold, centred
/// - - - - - - - - - - - - - - - - - - - - - - -
/// Billing Information                             ← bold
/// Customer Name                 Sayedul Haque Sarker   ← value flush right
/// - - - - - - - - - - - - - - - - - - - - - - -
/// Token                      1234_5678_9012_3456_7890   ← large, rule above/below
/// - - - - - - - - - - - - - - - - - - - - - - -
/// Payment Information
/// …
/// - - - - - - - - - - - - - - - - - - - - - - -
///    This receipt has been generated electronically
///                *** PAID ***
///                   *733#
/// ```
///
/// Dashed rules open every section and close the last one; rows are tight.
/// Rows matching [emphasisRules] ("token" by default) are pulled out of
/// their sections and printed as one block at the **bottom of the last
/// section**, just above the closing rule and the footer — large and bold,
/// a dashed rule above the block, the closing rule below it (Q3). Tap Agent's
/// slip relies on the backend sending token rows last; this template makes
/// that true whatever order they arrive in. The one thing a customer has to
/// type into a meter must be the easiest thing on the slip to find and read.
/// A section left with no ordinary rows is dropped.
///
/// The service logo is fetched through the app's image cache and
/// thresholded on its own; when it cannot be fetched in time the slot stays
/// blank and the TAP logo still prints, as on the agent app.
final class DefaultReceiptPrintTemplate implements ReceiptPrintTemplate {
  const DefaultReceiptPrintTemplate({
    this.emphasisRules = defaultReceiptEmphasisRules,
    this.logoBoxDots = 72,
    this.paidText = '*** PAID ***',
  });

  final List<ReceiptEmphasisRule> emphasisRules;
  final int logoBoxDots;
  final String paidText;
  static const int outerSectionSpace = 8;
  static const int innerSectionSpace = 4;

  @override
  PrintDocument build(ReceiptData data, ReceiptBrandingConfig branding) {
    final tapLogo = _asset(branding.tapLogo);
    final serviceLogo = data.hasLogo
        ? PrintNetworkImage(data.logoUrl!.trim())
        : null;

    // Ordinary rows stay in their sections; emphasised ones gather at the end.
    final emphasised = <ReceiptRow>[];
    final sections = <ReceiptSection>[];
    for (final section in data.sections) {
      final plain = <ReceiptRow>[];
      for (final row in section.rows) {
        (emphasisRules.emphasises(row) ? emphasised : plain).add(row);
      }
      if (plain.isNotEmpty) {
        sections.add(ReceiptSection(title: section.title, rows: plain));
      }
    }

    return PrintDocument([
      if (tapLogo != null || serviceLogo != null)
        PrintImageRow(
          left: serviceLogo,
          right: tapLogo == null ? null : PrintAssetImage(tapLogo),
          boxDots: logoBoxDots,
        ),
      const PrintSpacer(outerSectionSpace),
      PrintText(
        branding.title,
        scale: PrintTextScale.xlarge,
        bold: true,
        align: PrintAlign.center,
      ),
      const PrintSpacer(outerSectionSpace),

      // Dynamic Content
      for (final section in sections) ...[
        const PrintRule(style: PrintRuleStyle.dashed),
        const PrintSpacer(innerSectionSpace),
        PrintText(section.title, bold: true),
        const PrintSpacer(innerSectionSpace),
        const PrintRule(style: PrintRuleStyle.dashed),
        const PrintSpacer(innerSectionSpace),
        for (final row in section.rows)
          PrintKeyValue(
            row.label,
            row.displayValue,
            valueAlign: PrintAlign.right,
          ),
        const PrintSpacer(outerSectionSpace),
      ],
      // Emphasised block: a rule above the first row sets it apart; the
      // closing rule below serves as its bottom edge (no double line).
      for (final (index, row) in emphasised.indexed)
        PrintKeyValue(
          row.label,
          row.displayValue,
          valueAlign: PrintAlign.right,
          emphasis: PrintEmphasis(
            ruleAbove: index == 0 ? PrintRuleStyle.dashed : null,
            ruleBelow: null,
          ),
        ),
      if (emphasised.isNotEmpty) const PrintSpacer(innerSectionSpace),
      if (sections.isNotEmpty || emphasised.isNotEmpty)
        const PrintRule(style: PrintRuleStyle.dashed),
      const PrintSpacer(outerSectionSpace),

      // Footer Section
      PrintText(
        branding.footerText,
        scale: PrintTextScale.small,
        align: PrintAlign.center,
      ),
      if (branding.showStamp) ...[
        const PrintSpacer(outerSectionSpace),
        PrintText(paidText, bold: true, align: PrintAlign.center),
      ],
      if (branding.ussdCode.isNotEmpty) ...[
        const PrintSpacer(outerSectionSpace),
        PrintText(
          branding.ussdCode,
          scale: PrintTextScale.large,
          bold: true,
          align: PrintAlign.center,
        ),
      ],
    ]);
  }

  /// A bundled asset path, or `null` for anything the printer cannot take.
  static String? _asset(KitVisual visual) {
    final resolved = visual.resolved;
    if (resolved.isNetworkSource) return null;
    return resolved.sourceOrNull;
  }
}

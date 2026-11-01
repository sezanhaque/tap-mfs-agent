import '../ui/kit_visual.dart';

/// What the receipt paper draws that is **not** in the API answer: the title,
/// the footer line, the PAID stamp, the USSD code and the TAP logo (B10). One
/// per app; strings arrive already translated.
final class ReceiptBrandingConfig {
  const ReceiptBrandingConfig({
    required this.title,
    required this.footerText,
    required this.ussdCode,
    required this.tapLogo,
    required this.paidStamp,
    this.showStamp = true,
    this.paperMaxWidth = defaultPaperMaxWidth,
  });

  /// Widest the paper gets on a tablet, in logical pixels.
  static const double defaultPaperMaxWidth = 480;

  /// The receipt is an English document whatever the app language: these
  /// are the words on every TAP slip, on screen and on paper, untranslated.
  static const String defaultTitle = 'Money Receipt';
  static const String defaultFooterText =
      'This receipt has been generated electronically';

  /// "Money Receipt".
  final String title;

  /// "This receipt has been generated electronically".
  final String footerText;

  /// `*733#`. Empty hides the line.
  final String ussdCode;

  /// Top-right header logo, always shown.
  final KitVisual tapLogo;

  /// Drawn under the footer line when [showStamp] is true.
  final KitVisual paidStamp;
  final bool showStamp;
  final double paperMaxWidth;
}

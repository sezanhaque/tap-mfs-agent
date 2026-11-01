import '../core/printer/print_document.dart';
import '../core/printer/printer_device.dart';
import '../core/printer/printer_profile.dart';

/// What to print. The profile is resolved per device by the bloc from
/// `PrinterPrefs` unless the job pins one.
final class PrintJob {
  const PrintJob({required this.document, this.profile, this.label});

  final PrintDocument document;

  /// Forces a profile instead of the device's remembered one.
  final PrinterProfile? profile;

  /// For logs only. Never the receipt's content.
  final String? label;

  /// The capability / width test page (C7): app name, printer, profile, a
  /// ruler, English and Bangla sample lines, a stripe pattern and END.
  static PrintJob testPage({
    required PrinterDevice device,
    required PrinterProfile profile,
    required PrintTestPageStrings strings,
  }) => PrintJob(
    profile: profile,
    label: 'test-page',
    document: PrintDocument([
      PrintText(
        strings.title,
        scale: PrintTextScale.large,
        bold: true,
        align: PrintAlign.center,
      ),
      const PrintSpacer(8),
      PrintKeyValue(strings.appLabel, strings.appName),
      PrintKeyValue(strings.printerLabel, device.name ?? device.id),
      PrintKeyValue(
        strings.profileLabel,
        '${profile.paperWidthMm} mm · ${profile.dotsPerLine} dots · '
        '${profile.rasterMode.name}',
      ),
      const PrintSpacer(8),
      PrintText(strings.rulerHint, scale: PrintTextScale.small),
      const PrintRuler(),
      const PrintSpacer(8),
      const PrintRule(style: PrintRuleStyle.dashed),
      const PrintSpacer(6),
      PrintText(strings.sampleEnglish),
      PrintText(strings.sampleBangla),
      const PrintSpacer(6),
      const PrintRule(),
      const PrintSpacer(6),
      PrintBox([
        PrintKeyValue(
          strings.tokenLabel,
          '1234_5678_9012_3456_7890',
          emphasis: const PrintEmphasis(),
        ),
      ], dividerFraction: 0.5),
      const PrintSpacer(8),
      PrintText(strings.end, bold: true, align: PrintAlign.center),
    ]),
  );
}

/// Copy on the test page, already translated.
final class PrintTestPageStrings {
  const PrintTestPageStrings({
    required this.title,
    required this.appLabel,
    required this.appName,
    required this.printerLabel,
    required this.profileLabel,
    required this.rulerHint,
    required this.sampleEnglish,
    required this.sampleBangla,
    required this.tokenLabel,
    required this.end,
  });

  final String title;
  final String appLabel;
  final String appName;
  final String printerLabel;
  final String profileLabel;
  final String rulerHint;
  final String sampleEnglish;
  final String sampleBangla;
  final String tokenLabel;
  final String end;
}

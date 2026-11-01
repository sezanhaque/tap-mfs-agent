import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// Relative type size. The rasterizer maps a scale to dots for the profile.
enum PrintTextScale { small, normal, large, xlarge }

enum PrintAlign { left, center, right }

enum PrintRuleStyle { solid, dashed }

/// A document for a thermal printer, as **blocks**, not pixels and not
/// ESC/POS. A template builds one from domain data; the rasterizer turns it
/// into dots for a `PrinterProfile`. A new print design is a new template, a
/// new look is a new block or style — transport and encoder never change.
final class PrintDocument extends Equatable {
  const PrintDocument(this.blocks);

  final List<PrintBlock> blocks;

  @override
  List<Object?> get props => [blocks];
}

sealed class PrintBlock extends Equatable {
  const PrintBlock();
}

/// One paragraph, wrapped to the line.
final class PrintText extends PrintBlock {
  const PrintText(
    this.text, {
    this.scale = PrintTextScale.normal,
    this.bold = false,
    this.align = PrintAlign.left,
  });

  final String text;
  final PrintTextScale scale;
  final bool bold;
  final PrintAlign align;

  @override
  List<Object?> get props => [text, scale, bold, align];
}

/// The treatment of a row the template wants set apart (a prepaid token):
/// bigger type and a rule above and/or below.
final class PrintEmphasis extends Equatable {
  const PrintEmphasis({
    this.scale = PrintTextScale.large,
    this.ruleAbove = PrintRuleStyle.dashed,
    this.ruleBelow = PrintRuleStyle.dashed,
  });

  final PrintTextScale scale;
  final PrintRuleStyle? ruleAbove;
  final PrintRuleStyle? ruleBelow;

  @override
  List<Object?> get props => [scale, ruleAbove, ruleBelow];
}

/// Label left, value right, both wrapping in their column. With
/// [valueAlign] right the value hugs the paper's right edge, the way Tap
/// Agent pads its key/value lines.
final class PrintKeyValue extends PrintBlock {
  const PrintKeyValue(
    this.label,
    this.value, {
    this.scale = PrintTextScale.normal,
    this.boldLabel = true,
    this.valueAlign = PrintAlign.left,
    this.emphasis,
  });

  final String label;
  final String value;
  final PrintTextScale scale;
  final bool boldLabel;
  final PrintAlign valueAlign;
  final PrintEmphasis? emphasis;

  @override
  List<Object?> get props => [
    label,
    value,
    scale,
    boldLabel,
    valueAlign,
    emphasis,
  ];
}

/// A full-width horizontal rule.
final class PrintRule extends PrintBlock {
  const PrintRule({this.style = PrintRuleStyle.solid, this.thicknessDots = 2});

  final PrintRuleStyle style;
  final int thicknessDots;

  @override
  List<Object?> get props => [style, thicknessDots];
}

/// A full-width ruler with a tick and a dot-count label every [tickDots]
/// dots, so a test page shows at a glance whether the profile's width
/// matches the paper (edge case 21).
final class PrintRuler extends PrintBlock {
  const PrintRuler({this.tickDots = 48, this.heightDots = 40});

  final int tickDots;
  final int heightDots;

  @override
  List<Object?> get props => [tickDots, heightDots];
}

/// Blank paper.
final class PrintSpacer extends PrintBlock {
  const PrintSpacer(this.dots);

  final int dots;

  @override
  List<Object?> get props => [dots];
}

/// Where a picture comes from. A bundled asset path is resolved by the
/// rasterizer (which has Flutter); raw pixels are already decoded.
sealed class PrintImageSource extends Equatable {
  const PrintImageSource();
}

final class PrintAssetImage extends PrintImageSource {
  const PrintAssetImage(this.path);

  final String path;

  @override
  List<Object?> get props => [path];
}

/// A picture fetched over HTTP through the app's image cache (a biller
/// logo). Unreachable within the rasterizer timeout means the block prints
/// nothing, never a broken-image glyph.
final class PrintNetworkImage extends PrintImageSource {
  const PrintNetworkImage(this.url);

  final String url;

  @override
  List<Object?> get props => [url];
}

final class PrintRgbaImage extends PrintImageSource {
  const PrintRgbaImage(this.rgba, {required this.width, required this.height});

  final Uint8List rgba;
  final int width;
  final int height;

  @override
  List<Object?> get props => [width, height, rgba.length];
}

/// Pixels darker than this luma (0–255) print black. 190 keeps mid-tone
/// brand colours while anti-aliased edges and paper white stay blank — Tap
/// Agent's logo threshold.
const int defaultPrintImageThreshold = 190;

/// A picture fitted into [heightDots] tall, aspect kept, thresholded to
/// black and white at [threshold] (independent of the text threshold).
final class PrintImage extends PrintBlock {
  const PrintImage(
    this.source, {
    required this.heightDots,
    this.align = PrintAlign.center,
    this.maxWidthFraction = 1.0,
    this.threshold = defaultPrintImageThreshold,
  });

  final PrintImageSource source;
  final int heightDots;
  final PrintAlign align;

  /// Cap on the width as a fraction of the line, for a stamp that must not
  /// span the paper.
  final double maxWidthFraction;
  final int threshold;

  @override
  List<Object?> get props => [
    source,
    heightDots,
    align,
    maxWidthFraction,
    threshold,
  ];
}

/// Two pictures on one band: [left] at the left edge, [right] at the right
/// edge, each fitted into a `boxDots × boxDots` square — the receipt header
/// (service logo left, TAP logo right). A missing or unloadable side leaves
/// its slot blank; the band keeps its height so the layout never shifts.
final class PrintImageRow extends PrintBlock {
  const PrintImageRow({
    this.left,
    this.right,
    this.boxDots = 72,
    this.sidePadDots = 16,
    this.threshold = defaultPrintImageThreshold,
  });

  final PrintImageSource? left;
  final PrintImageSource? right;
  final int boxDots;
  final int sidePadDots;
  final int threshold;

  @override
  List<Object?> get props => [left, right, boxDots, sidePadDots, threshold];
}

/// Children inside an outline. With [dividerFraction] the key/value children
/// share one vertical divider down the box, like the on-screen section.
final class PrintBox extends PrintBlock {
  const PrintBox(
    this.children, {
    this.border = PrintRuleStyle.dashed,
    this.paddingDots = 12,
    this.cornerRadiusDots = 10,
    this.dividerFraction,
  });

  final List<PrintBlock> children;
  final PrintRuleStyle? border;
  final int paddingDots;
  final int cornerRadiusDots;
  final double? dividerFraction;

  @override
  List<Object?> get props => [
    children,
    border,
    paddingDots,
    cornerRadiusDots,
    dividerFraction,
  ];
}

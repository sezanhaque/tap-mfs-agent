import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../helper/colors_utils.dart';
import '../models/receipt_details/receipt_details_response_data_model.dart';
import '../util/image_constants.dart';

/// Horizontal alignment for the value (right) column.
enum ValueAlign { left, right }

/// A single key/value row. Key sits in the left column, value in the right
/// column. The vertical dashed divider separates them.
class ReceiptKeyValueRow {
  /// Key fragments that mark a row for emphasis, matched case-insensitively as
  /// a substring of [key] — so 'token' catches "Token No." and "token id".
  ///
  /// Emphasis is a print-only treatment: only the ESC/POS path in
  /// `ThermalPrinterService` reads this, and the rendered PNG draws every row
  /// alike. Add future keys here.
  static const List<String> emphasisKeys = <String>['token'];

  final String key;
  final String value;

  const ReceiptKeyValueRow(this.key, this.value);

  /// Whether this row prints in the larger, bolder emphasised type.
  bool get isEmphasised {
    final String lowerKey = key.toLowerCase();
    return emphasisKeys.any((String hint) => lowerKey.contains(hint.toLowerCase()));
  }
}

/// A titled block of key/value rows (e.g. "Billing Information"). The header is
/// drawn above a fully dashed rounded box that wraps the rows.
///
/// [valueAlign] overrides [ReceiptData.defaultValueAlign] for this section only.
class ReceiptSection {
  final String header;
  final List<ReceiptKeyValueRow> rows;
  final ValueAlign? valueAlign;

  const ReceiptSection({
    required this.header,
    required this.rows,
    this.valueAlign,
  });
}

/// The full data model the renderer consumes — decoupled from the API model so
/// the renderer can be reused/tested independently. Build it from an API
/// response via [ReceiptRenderer.fromResponse].
class ReceiptData {
  /// Left-aligned header logo (service logo).
  final ui.Image? leftLogo;

  /// Right-aligned header logo (TAP logo).
  final ui.Image? rightLogo;

  final String title;
  final List<ReceiptSection> sections;
  final String footerText;

  /// When true and [stampImage] is set, the PAID seal image is drawn.
  final bool showStamp;

  /// PAID seal image (already tilted in the asset — drawn upright).
  final ui.Image? stampImage;

  /// Code shown under the seal (e.g. "*733#").
  final String footerCode;
  final ValueAlign defaultValueAlign;

  const ReceiptData({
    required this.leftLogo,
    required this.rightLogo,
    required this.title,
    required this.sections,
    this.footerText = 'This receipt has been generated electronically',
    this.showStamp = true,
    this.stampImage,
    this.footerCode = '',
    this.defaultValueAlign = ValueAlign.left,
  });
}

// ____ Internal measurement structs (measure pass output, reused in paint) ____

class _RowLayout {
  final TextPainter keyPainter;
  final TextPainter valuePainter;
  final double height;

  _RowLayout(this.keyPainter, this.valuePainter, this.height);
}

class _SectionLayout {
  final TextPainter headerPainter;
  final List<_RowLayout> rows;
  final double boxHeight;

  _SectionLayout(this.headerPainter, this.rows, this.boxHeight);
}

/// Renders a money receipt to a rasterized PNG optimized for POS thermal
/// printers (fixed print width, dynamic height).
///
/// Uses pure `dart:ui` (`PictureRecorder`/`Canvas`/`TextPainter`) — NOT
/// `RepaintBoundary`/widget-screenshot — so output is independent of the widget
/// tree and device pixel ratio, giving pixel-accurate thermal widths.
///
/// Architecture is measure-then-draw: every text block is measured with a
/// `TextPainter` first to compute row heights and total image height, then
/// everything is painted in a single pass at exact coordinates (no hardcoded Y
/// offsets).
class ReceiptRenderer {
  /// Flat ratio for the vertical divider. 0.5 = centered in the box. Computed
  /// once per image and reused for every row/section so columns line up.
  static const double dividerRatio = 0.5;

  /// Default resolution multiplier. Layout is computed in logical [width] units,
  /// then the canvas is scaled by this factor so the exported PNG is sharper
  /// (384 logical → 1152px at 3x). Tune via the `supersample` arg of [render].
  static const double defaultSupersample = 3.0;

  static const String _font = 'Roboto';
  static const Color _black = Color(0xFF000000);

  /// Render [data] to PNG bytes. [width] is the logical thermal print width
  /// (default 384; pass 576 for wider heads). [supersample] multiplies output
  /// resolution without changing layout.
  Future<Uint8List> render(
    ReceiptData data, {
    double width = 576,
    double supersample = defaultSupersample,
  }) async {
    // Everything scales relative to the 384px baseline so 384 and 576 both look
    // balanced.
    final double scale = width / 384.0;

    // ---- scaled typography & spacing constants (logical units) ----
    final double pagePad = 16 * scale; // left/right page padding
    final double boxPadH = 12 * scale; // box inner horizontal padding
    final double boxPadV = 6 * scale; // box inner vertical padding
    final double boxRadius = 10 * scale; // box corner radius
    final double colGap = 8 * scale; // gap each side of the divider
    final double rowVPad = 4 * scale; // vertical padding inside a row
    final double sectionHeaderGap = 8 * scale; // header text -> box gap
    final double sectionGap = 16 * scale; // gap after each section box
    final double blockGap = 12 * scale; // generic vertical gap (title/footer)
    final double titleFontSize = 22 * scale;
    final double sectionFontSize = 16 * scale;
    final double keyFontSize = 14 * scale;
    final double valueFontSize = 14 * scale;
    final double footerFontSize = 12 * scale;
    final double codeFontSize = 16 * scale;
    final double dashLen = 4 * scale;
    final double dashGap = 3 * scale;
    final double lineW = 1.2 * scale;
    final double logoBox = 72 * scale;
    final double headerVPad = 6 * scale;

    // Fixed divider X — computed ONCE, centered in the box, reused everywhere.
    final double dividerX = width * dividerRatio;
    final double boxLeft = pagePad;
    final double boxRight = width - pagePad;

    // Column wrap widths derived from the fixed divider + box inner padding.
    final double keyMaxW = (dividerX - colGap) - (boxLeft + boxPadH);
    final double valueMaxW = (boxRight - boxPadH) - (dividerX + colGap);

    // ---- text styles ----
    final titleStyle = TextStyle(
      fontFamily: _font,
      fontSize: titleFontSize,
      fontWeight: FontWeight.w900,
      color: _black,
    );
    final sectionStyle = TextStyle(
      fontFamily: _font,
      fontSize: sectionFontSize,
      fontWeight: FontWeight.w900,
      color: _black,
    );
    final keyStyle = TextStyle(
      fontFamily: _font,
      fontSize: keyFontSize,
      fontWeight: FontWeight.bold,
      color: _black,
    );
    final valueStyle = TextStyle(
      fontFamily: _font,
      fontSize: valueFontSize,
      color: COLOR_INPUT_TEXT,
    );
    final footerStyle = TextStyle(
      fontFamily: _font,
      fontSize: footerFontSize,
      color: SubTextColor,
    );
    final codeStyle = TextStyle(
      fontFamily: _font,
      fontSize: codeFontSize,
      fontWeight: FontWeight.bold,
      color: _black,
    );

    // ============================ MEASURE PASS ============================
    // Build & lay out every TextPainter. Values use maxLines:null and
    // layout(maxWidth: valueMaxW) so long text wraps within the right column and
    // never overflows/clips. Row height = taller of (key block, value block).
    final List<_SectionLayout> layouts = [];
    for (final section in data.sections) {
      final headerPainter = _tp(section.header, sectionStyle)
        ..layout(maxWidth: width - 2 * pagePad);

      final ValueAlign align = section.valueAlign ?? data.defaultValueAlign;
      final TextAlign valueAlign = align == ValueAlign.right
          ? TextAlign.right
          : TextAlign.left;

      final rows = <_RowLayout>[];
      double rowsTotal = 0;
      for (final row in section.rows) {
        final keyPainter = _tp(row.key, keyStyle)..layout(maxWidth: keyMaxW);

        final valuePainter = _tp(row.value, valueStyle, align: valueAlign);
        // For right-aligned values, pin width to the full column so text hugs
        // the right edge; left-aligned values keep their natural width.
        valuePainter.layout(
          minWidth: valueAlign == TextAlign.right ? valueMaxW : 0,
          maxWidth: valueMaxW,
        );

        final double h =
            math.max(keyPainter.height, valuePainter.height) + 2 * rowVPad;
        rowsTotal += h;
        rows.add(_RowLayout(keyPainter, valuePainter, h));
      }
      final double boxHeight = rowsTotal + 2 * boxPadV;
      layouts.add(_SectionLayout(headerPainter, rows, boxHeight));
    }

    final titlePainter = _tp(data.title, titleStyle, align: TextAlign.center)
      ..layout(maxWidth: width - 2 * pagePad);
    final footerPainter = _tp(
      data.footerText,
      footerStyle,
      align: TextAlign.center,
    )..layout(maxWidth: width - 2 * pagePad);
    final TextPainter? codePainter = data.footerCode.isEmpty
        ? null
        : (_tp(data.footerCode, codeStyle, align: TextAlign.center)
            ..layout(maxWidth: width - 2 * pagePad));

    // PAID seal sizing (aspect-preserved).
    double stampW = 0;
    double stampH = 0;
    final bool hasStamp = data.showStamp && data.stampImage != null;
    if (hasStamp) {
      stampW = width * 0.20;
      stampH = stampW * data.stampImage!.height / data.stampImage!.width;
    }

    // ---- accumulate total height (logical) ----
    final bool hasHeader = data.leftLogo != null || data.rightLogo != null;
    final double headerBandH = hasHeader ? logoBox + 2 * headerVPad : 0;

    double total = 0;
    if (hasHeader) total += headerBandH;
    total += blockGap + titlePainter.height + blockGap;
    for (final sl in layouts) {
      total +=
          sl.headerPainter.height +
          sectionHeaderGap +
          sl.boxHeight +
          sectionGap;
    }
    total += footerPainter.height + blockGap;
    if (hasStamp) total += stampH + blockGap;
    if (codePainter != null) total += codePainter.height + blockGap;
    total += pagePad; // bottom padding

    // ============================= PAINT PASS =============================
    // Record in logical coordinates but scale the canvas so the rasterized
    // image is `supersample`x larger (sharper text + logos).
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder,
      Rect.fromLTWH(0, 0, width * supersample, total * supersample),
    );
    canvas.scale(supersample);

    // white background
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width, total),
      Paint()..color = const Color(0xFFFFFFFF),
    );

    double y = 0;

    // ---- header: white background, logos only (no band, no rule) ----
    if (hasHeader) {
      final double logoY = headerVPad;
      if (data.leftLogo != null) {
        _drawImageFit(
          canvas,
          data.leftLogo!,
          Rect.fromLTWH(pagePad, logoY, logoBox, logoBox),
        );
      }
      if (data.rightLogo != null) {
        _drawImageFit(
          canvas,
          data.rightLogo!,
          Rect.fromLTWH(width - pagePad - logoBox, logoY, logoBox, logoBox),
        );
      }
      y = headerBandH;
    }

    // ---- title (centered, black) ----
    y += blockGap;
    titlePainter.paint(canvas, Offset((width - titlePainter.width) / 2, y));
    y += titlePainter.height + blockGap;

    // ---- sections ----
    final Paint dashPaint = Paint()
      ..color = SubTextColor.withValues(alpha: 0.85)
      ..strokeWidth = lineW
      ..style = PaintingStyle.stroke;

    for (final sl in layouts) {
      // bold section header (left aligned), drawn ABOVE the box
      sl.headerPainter.paint(canvas, Offset(pagePad, y));
      y += sl.headerPainter.height + sectionHeaderGap;

      // box geometry
      final double boxTop = y;
      final Rect boxRect = Rect.fromLTWH(
        boxLeft,
        boxTop,
        boxRight - boxLeft,
        sl.boxHeight,
      );

      // rows inside the box
      double rowY = boxTop + boxPadV;
      for (final rl in sl.rows) {
        final double rh = rl.height;
        // vertical-center key against the row
        rl.keyPainter.paint(canvas, Offset(boxLeft + boxPadH, rowY + rowVPad));
        // value column starts just right of the divider; right-aligned values
        // already hug the right edge (painter width == column width)
        rl.valuePainter.paint(
          canvas,
          Offset(dividerX + colGap, rowY + rowVPad),
        );
        rowY += rh;
      }

      // centered vertical dashed divider spanning the box interior
      _drawDashedLine(
        canvas,
        Offset(dividerX, boxTop + boxPadV),
        Offset(dividerX, boxTop + sl.boxHeight - boxPadV),
        dashPaint,
        dash: dashLen,
        gap: dashGap,
      );

      // full dashed rounded border around the box
      final Path boxPath = Path()
        ..addRRect(
          RRect.fromRectAndRadius(boxRect, Radius.circular(boxRadius)),
        );
      _drawDashedPath(canvas, boxPath, dashPaint, dash: dashLen, gap: dashGap);

      y = boxTop + sl.boxHeight + sectionGap;
    }

    // ---- footer text (centered, gray) ----
    footerPainter.paint(canvas, Offset((width - footerPainter.width) / 2, y));
    y += footerPainter.height + blockGap;

    // ---- PAID seal image (centered) ----
    if (hasStamp) {
      _drawImageFit(
        canvas,
        data.stampImage!,
        Rect.fromLTWH((width - stampW) / 2, y, stampW, stampH),
      );
      y += stampH + blockGap;
    }

    // ---- footer code "*733#" (centered, black bold) ----
    if (codePainter != null) {
      codePainter.paint(canvas, Offset((width - codePainter.width) / 2, y));
      y += codePainter.height + blockGap;
    }

    // ---- rasterize at supersampled resolution ----
    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = await picture.toImage(
      (width * supersample).ceil(),
      (total * supersample).ceil(),
    );
    final ByteData? bytes = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    image.dispose();
    return bytes!.buffer.asUint8List();
  }

  /// Build a left-to-right [TextPainter] that wraps to unlimited lines.
  TextPainter _tp(
    String text,
    TextStyle style, {
    TextAlign align = TextAlign.left,
  }) {
    return TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textAlign: align,
      maxLines: null,
    );
  }

  /// Draw [img] scaled to fit (preserving aspect ratio) and centered in [box].
  void _drawImageFit(Canvas canvas, ui.Image img, Rect box) {
    final double iw = img.width.toDouble();
    final double ih = img.height.toDouble();
    if (iw == 0 || ih == 0) return;
    final double fit = math.min(box.width / iw, box.height / ih);
    final double dw = iw * fit;
    final double dh = ih * fit;
    final Rect dst = Rect.fromLTWH(
      box.left + (box.width - dw) / 2,
      box.top + (box.height - dh) / 2,
      dw,
      dh,
    );
    canvas.drawImageRect(
      img,
      Rect.fromLTWH(0, 0, iw, ih),
      dst,
      Paint()
        ..filterQuality = FilterQuality.high
        ..isAntiAlias = true,
    );
  }

  /// Draw a dashed straight line from [start] to [end] (used for the divider).
  static void _drawDashedLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint, {
    double dash = 4,
    double gap = 3,
  }) {
    final double dx = end.dx - start.dx;
    final double dy = end.dy - start.dy;
    final double dist = math.sqrt(dx * dx + dy * dy);
    if (dist == 0) return;
    final double ux = dx / dist;
    final double uy = dy / dist;
    double drawn = 0;
    while (drawn < dist) {
      final double seg = math.min(dash, dist - drawn);
      canvas.drawLine(
        Offset(start.dx + ux * drawn, start.dy + uy * drawn),
        Offset(start.dx + ux * (drawn + seg), start.dy + uy * (drawn + seg)),
        paint,
      );
      drawn += dash + gap;
    }
  }

  /// Dash any [path] (used for the rounded section border). Walks each path
  /// metric extracting [dash]-length segments separated by [gap].
  static void _drawDashedPath(
    Canvas canvas,
    Path path,
    Paint paint, {
    double dash = 4,
    double gap = 3,
  }) {
    for (final ui.PathMetric metric in path.computeMetrics()) {
      double dist = 0;
      while (dist < metric.length) {
        final double next = math.min(dist + dash, metric.length);
        canvas.drawPath(metric.extractPath(dist, next), paint);
        dist += dash + gap;
      }
    }
  }

  // ____________________ Loaders & API mapper ____________________

  /// Load a bundled asset into a [ui.Image], decoded at [targetWidth] for
  /// sharpness. Returns null on failure.
  static Future<ui.Image?> _loadAsset(
    String path, {
    int targetWidth = 600,
  }) async {
    try {
      final ByteData data = await rootBundle.load(path);
      final ui.Codec codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(),
        targetWidth: targetWidth,
      );
      final ui.FrameInfo frame = await codec.getNextFrame();
      return frame.image;
    } catch (_) {
      return null;
    }
  }

  /// Load a network image into a [ui.Image], decoded at [targetWidth] for
  /// sharpness. Returns null on empty URL or any failure (caller falls back to
  /// the TAP logo).
  static Future<ui.Image?> _loadNetwork(
    String url, {
    int targetWidth = 600,
  }) async {
    if (url.isEmpty) return null;
    try {
      final ByteData data = await NetworkAssetBundle(Uri.parse(url)).load(url);
      final ui.Codec codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(),
        targetWidth: targetWidth,
      );
      final ui.FrameInfo frame = await codec.getNextFrame();
      return frame.image;
    } catch (_) {
      return null;
    }
  }

  /// Build a [ReceiptData] from the API response model. Loads the service logo
  /// (network, left), the TAP logo (asset, right) and the PAID seal (asset).
  /// Falls back to the TAP logo if the network logo fails to load.
  static Future<ReceiptData> fromResponse(
    ReceiptDetailsResponseDataModel model, {
    String? title,
    ValueAlign defaultValueAlign = ValueAlign.left,
  }) async {
    final ui.Image? tapLogo = await _loadAsset(ImageConstants.TAP_LOGO);
    final ui.Image? serviceLogo = await _loadNetwork(model.logo ?? '');
    final ui.Image? paidSeal = await _loadAsset(ImageConstants.PAID_LOGO);

    /// testing purpose only
    // model.billingData?.addAll([
    //   BillingDataModel(
    //     title: "Test",
    //     billDetails: <BillDetailsModel>[
    //       BillDetailsModel(label: 'Student ID', value: 'N/A asdadas asdasdasd asdasdsa afafdadfadf afadf adfasdasd'),
    //       BillDetailsModel(label: 'Student ID', value: 'N/A'),
    //       BillDetailsModel(label: 'Student ID', value: 'N/A'),
    //       BillDetailsModel(label: 'Student ID', value: 'N/A'),
    //     ],
    //   ),
    //   BillingDataModel(
    //     title: "Test",
    //     billDetails: <BillDetailsModel>[
    //       BillDetailsModel(label: 'Student ID', value: 'N/A'),
    //       BillDetailsModel(label: 'Student ID', value: 'N/A'),
    //       BillDetailsModel(label: 'Student ID', value: 'N/A'),
    //       BillDetailsModel(label: 'Student ID', value: 'N/A'),
    //     ],
    //   ),
    // ]);

    final sections = (model.billingData ?? [])
        .map(
          (b) => ReceiptSection(
            header: b.title ?? '',
            rows: (b.billDetails ?? [])
                .map((d) => ReceiptKeyValueRow(d.label ?? '', d.value ?? ''))
                .toList(),
          ),
        )
        .toList();

    return ReceiptData(
      leftLogo: serviceLogo,
      rightLogo: tapLogo,
      title: title ?? "Money Receipt",
      sections: sections,
      showStamp: true,
      stampImage: paidSeal,
      footerCode: '*733#',
      defaultValueAlign: defaultValueAlign,
    );
  }
}

/*
================================ SAMPLE USAGE ================================
Build in-app via ReceiptRenderer.fromResponse(model) which loads logos + the
PAID seal. Manual example (logos/seal null here for brevity):

Future<void> _sample() async {
  final data = ReceiptData(
    leftLogo: null,
    rightLogo: null,
    stampImage: null, // in-app: PAID_LOGO ui.Image
    title: 'Money Receipt',
    sections: const [
      ReceiptSection(
        header: 'Billing Information',
        rows: [
          ReceiptKeyValueRow('Student ID', 'N/A'),
          ReceiptKeyValueRow('Bill Amount', '10.00'),
        ],
      ),
      ReceiptSection(
        header: 'Payment Information',
        rows: [
          ReceiptKeyValueRow('Total Paid Amount', '10.00'),
          ReceiptKeyValueRow('Payment Date', '2025-01-01 16:07:02'),
          ReceiptKeyValueRow('Transaction ID', 'SPPVMEYPHQ8LFJ'),
        ],
      ),
    ],
    footerCode: '*733#',
  );
  // 384 logical width, 3x supersample -> 1152px wide PNG
  final Uint8List png = await ReceiptRenderer().render(data);
  // wider head + lighter resolution:
  // final png2 = await ReceiptRenderer().render(data, width: 576, supersample: 2);
}
============================================================================
*/

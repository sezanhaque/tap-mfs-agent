import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../../core/printer/bit_packer.dart';
import '../../core/printer/print_document.dart';
import '../../core/printer/printer_profile.dart';
import '../../ui/kit_visual.dart';
import '../../ui/kit_visual_raster.dart';

/// Resolves a [PrintImageSource] to pixels no larger than the box. The
/// default decodes bundled assets through `shared/ui/visual`; tests inject
/// their own. The rasterizer disposes what it gets.
typedef PrintImageResolver =
    Future<ui.Image?> Function(
      PrintImageSource source, {
      required int maxWidth,
      required int maxHeight,
    });

/// `PrintDocument` → ESC/POS raster bands at the profile's dot width (C1).
///
/// Measure, then paint, then pack: every block is laid out once with
/// `TextPainter` into a list of paint ops with absolute y, and the paper is
/// painted in **slices** of [sliceRows] rows — each slice is one
/// `PictureRecorder`, one `ui.Image` (disposed at once), one RGBA buffer
/// moved to a worker isolate and packed there (§7.3, §7.4). Peak memory is
/// one slice: 384 × 480 × 4 ≈ 737 KB on 58 mm, 1.1 MB on 80 mm.
///
/// Pure black on white, no greys: text is thresholded at [threshold], rules
/// are solid or dashed strokes, and every picture is binarised **on its own**
/// at its block's threshold before it is painted, so a coloured logo keeps
/// its mid-tones while text edges stay crisp. The app's fonts are used so
/// Bangla prints (§6.6).
class PrintRasterizer {
  PrintRasterizer({
    required this.profile,
    this.sliceRows = defaultSliceRows,
    this.threshold = BitPacker.defaultThreshold,
    this.fontFamily,
    this.fontFamilyFallback,
    this.sidePaddingDots = 0,
    PrintImageResolver? resolveImage,
  }) : assert(sliceRows % 24 == 0, 'sliceRows must be a multiple of 24'),
       _resolveImage = resolveImage ?? _defaultResolver;

  static const int defaultSliceRows = 480;

  final PrinterProfile profile;
  final int sliceRows;
  final int threshold;
  final String? fontFamily;
  final List<String>? fontFamilyFallback;
  final int sidePaddingDots;
  final PrintImageResolver _resolveImage;

  int get _width => profile.dotsPerLine;

  /// Everything scales from the 58 mm head, like Tap Agent's renderer, so
  /// 80 mm paper gets proportionally larger type rather than more columns.
  double get _scale => _width / 384.0;

  double _fontSize(PrintTextScale scale) =>
      switch (scale) {
        PrintTextScale.small => 18.0,
        PrintTextScale.normal => 22.0,
        PrintTextScale.large => 30.0,
        PrintTextScale.xlarge => 38.0,
      } *
      _scale;

  static const ui.Color _black = ui.Color(0xFF000000);
  static const ui.Color _white = ui.Color(0xFFFFFFFF);

  /// The whole document as ESC/POS bands, in order. Total height is also
  /// returned for logging and tests.
  Future<PrintRaster> render(PrintDocument document) async {
    final images = <PrintImageSource, ui.Image>{};
    try {
      for (final slot in _imageSlots(document.blocks)) {
        if (images.containsKey(slot.source)) continue;
        final raw = await _resolveImage(
          slot.source,
          maxWidth: slot.maxWidth,
          maxHeight: slot.maxHeight,
        );
        if (raw == null) continue;
        try {
          images[slot.source] = await _binarize(raw, slot.threshold);
        } finally {
          raw.dispose();
        }
      }

      final content = _layout(
        document.blocks,
        x: sidePaddingDots.toDouble(),
        width: (_width - 2 * sidePaddingDots).toDouble(),
        images: images,
        dividerFraction: null,
      );
      final totalRows = content.height.ceil();
      if (totalRows == 0) return const PrintRaster(bands: [], rows: 0);

      final bands = <Uint8List>[];
      for (var top = 0; top < totalRows; top += sliceRows) {
        final rows = math.min(sliceRows, totalRows - top);
        final rgba = await _paintSlice(content, top, rows);
        bands.addAll(
          await BitPacker.packBandsInIsolate(
            rgba,
            width: _width,
            height: rows,
            profile: profile,
            threshold: threshold,
          ),
        );
      }
      return PrintRaster(bands: bands, rows: totalRows);
    } finally {
      for (final image in images.values) {
        image.dispose();
      }
    }
  }

  Future<Uint8List> _paintSlice(_Laid content, int top, int rows) async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder)
      ..drawRect(
        ui.Rect.fromLTWH(0, 0, _width.toDouble(), rows.toDouble()),
        ui.Paint()..color = _white,
      )
      ..translate(0, -top.toDouble());
    final sliceRect = ui.Rect.fromLTWH(
      0,
      top.toDouble(),
      _width.toDouble(),
      rows.toDouble(),
    );
    for (final op in content.ops) {
      if (op.bounds.overlaps(sliceRect)) op.paint(canvas);
    }
    final picture = recorder.endRecording();
    final image = await picture.toImage(_width, rows);
    picture.dispose();
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      return data!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  // ---------------------------------------------------------------- layout

  _Laid _layout(
    List<PrintBlock> blocks, {
    required double x,
    required double width,
    required Map<PrintImageSource, ui.Image> images,
    required double? dividerFraction,
  }) {
    final ops = <_PaintOp>[];
    var y = 0.0;
    for (final block in blocks) {
      final laid = _layoutBlock(
        block,
        x: x,
        width: width,
        images: images,
        dividerFraction: dividerFraction,
      );
      ops.addAll(laid.ops.map((op) => op.shifted(y)));
      y += laid.height;
    }
    return _Laid(ops, y);
  }

  _Laid _layoutBlock(
    PrintBlock block, {
    required double x,
    required double width,
    required Map<PrintImageSource, ui.Image> images,
    required double? dividerFraction,
  }) {
    switch (block) {
      case PrintText(:final text, :final scale, :final bold, :final align):
        final painter = _painter(
          text,
          _fontSize(scale),
          bold: bold,
          align: align,
          maxWidth: width,
        );
        final dx = _alignX(align, x, width, painter.width);
        return _Laid([
          _PaintOp(
            ui.Rect.fromLTWH(dx, 0, painter.width, painter.height),
            (c, dy) => painter.paint(c, ui.Offset(dx, dy)),
          ),
        ], painter.height);

      case PrintKeyValue():
        return _layoutKeyValue(
          block,
          x: x,
          width: width,
          dividerFraction: dividerFraction,
        );

      case PrintRule(:final style, :final thicknessDots):
        final t = thicknessDots.toDouble();
        return _Laid([
          _PaintOp(
            ui.Rect.fromLTWH(x, 0, width, t),
            (c, dy) => _strokeLine(
              c,
              ui.Offset(x, dy + t / 2),
              ui.Offset(x + width, dy + t / 2),
              t,
              style,
            ),
          ),
        ], t);

      case PrintSpacer(:final dots):
        return _Laid(const [], dots.toDouble());

      case PrintRuler(:final tickDots, :final heightDots):
        return _layoutRuler(tickDots, heightDots);

      case PrintImage(:final source, :final heightDots, :final align):
        final image = images[source];
        if (image == null) return const _Laid([], 0);
        final w = image.width.toDouble();
        final h = image.height.toDouble();
        final dx = _alignX(align, x, width, w);
        return _Laid([
          _PaintOp(
            ui.Rect.fromLTWH(dx, 0, w, h),
            (c, dy) => c.drawImage(image, ui.Offset(dx, dy), ui.Paint()),
          ),
        ], math.max(h, heightDots.toDouble()));

      case PrintImageRow(
        :final left,
        :final right,
        :final boxDots,
        :final sidePadDots,
      ):
        final box = boxDots.toDouble();
        final pad = sidePadDots.toDouble();
        final ops = <_PaintOp>[];
        void place(PrintImageSource? source, double boxLeft) {
          final image = source == null ? null : images[source];
          if (image == null) return;
          // Centred in its box, like the agent's `_drawImageFit`.
          final dx = boxLeft + (box - image.width) / 2;
          final dyIn = (box - image.height) / 2;
          ops.add(
            _PaintOp(
              ui.Rect.fromLTWH(
                dx,
                dyIn,
                image.width.toDouble(),
                image.height.toDouble(),
              ),
              (c, dy) =>
                  c.drawImage(image, ui.Offset(dx, dy + dyIn), ui.Paint()),
            ),
          );
        }
        place(left, x + pad);
        place(right, x + width - pad - box);
        return _Laid(ops, box);

      case PrintBox(
        :final children,
        :final border,
        :final paddingDots,
        :final cornerRadiusDots,
        :final dividerFraction,
      ):
        final pad = paddingDots * _scale;
        final inner = _layout(
          children,
          x: x + pad,
          width: width - 2 * pad,
          images: images,
          dividerFraction: dividerFraction,
        );
        final height = inner.height + 2 * pad;
        final ops = <_PaintOp>[...inner.ops.map((op) => op.shifted(pad))];
        if (border != null) {
          ops.add(
            _PaintOp(
              ui.Rect.fromLTWH(x, 0, width, height),
              (c, dy) => _strokeRRect(
                c,
                ui.Rect.fromLTWH(x, dy, width, height),
                cornerRadiusDots * _scale,
                border,
              ),
            ),
          );
        }
        if (dividerFraction != null) {
          final dx = x + width * dividerFraction;
          ops.add(
            _PaintOp(
              ui.Rect.fromLTWH(dx - 1, pad, 2, inner.height),
              (c, dy) => _strokeLine(
                c,
                ui.Offset(dx, dy + pad),
                ui.Offset(dx, dy + height - pad),
                2 * _scale,
                border ?? PrintRuleStyle.dashed,
              ),
            ),
          );
        }
        return _Laid(ops, height);
    }
  }

  /// Tap Agent's `_keyValueLine`, in dots: label and value share one line
  /// when both fit, with the value flush right; otherwise the value goes
  /// beneath the label on the full width, wrapping there if it must. Only
  /// left-aligned values (a divider layout) use two columns.
  _Laid _layoutKeyValue(
    PrintKeyValue block, {
    required double x,
    required double width,
    required double? dividerFraction,
  }) {
    final emphasis = block.emphasis;
    final scale = emphasis?.scale ?? block.scale;
    final size = _fontSize(scale);
    final gap = 8 * _scale;
    final rowPad = 2 * _scale;
    final split = dividerFraction ?? 0.5;
    final bold = emphasis != null;
    final flushRight = block.valueAlign == PrintAlign.right;

    // Natural widths first: most pairs fit one line.
    final labelNatural = _painter(
      block.label,
      size,
      bold: block.boldLabel,
      align: PrintAlign.left,
      maxWidth: width,
    );
    final valueNatural = _painter(
      block.value,
      size,
      bold: bold,
      align: block.valueAlign,
      maxWidth: width,
    );

    final ops = <_PaintOp>[];
    var y = 0.0;
    final ruleT = 2 * _scale;
    if (emphasis?.ruleAbove case final style?) {
      ops.add(_ruleOp(x, y, width, ruleT, style));
      y += ruleT + rowPad;
    }
    final textTop = y + rowPad;

    void paint(TextPainter painter, double px, double py) {
      ops.add(
        _PaintOp(
          ui.Rect.fromLTWH(px, py, painter.width, painter.height),
          (c, dy) => painter.paint(c, ui.Offset(px, dy + py)),
        ),
      );
    }

    final oneLine =
        flushRight &&
        labelNatural.width + gap + valueNatural.width <= width &&
        !labelNatural.didExceedMaxLines &&
        valueNatural.computeLineMetrics().length == 1 &&
        labelNatural.computeLineMetrics().length == 1;
    if (oneLine) {
      paint(labelNatural, x, textTop);
      paint(valueNatural, x + width - valueNatural.width, textTop);
      y = textTop + math.max(labelNatural.height, valueNatural.height) + rowPad;
    } else if (flushRight) {
      // Too wide to share a line: label first, value right-aligned beneath
      // on the **full** width. A value that needs more than one line (a long
      // token with no spaces breaks mid-word) wraps there too, never in a
      // half-width column with the left half blank.
      paint(labelNatural, x, textTop);
      final valueTop = textTop + labelNatural.height;
      final value = _painter(
        block.value,
        size,
        bold: bold,
        align: PrintAlign.right,
        maxWidth: width,
        minWidth: width,
      );
      paint(value, x, valueTop);
      y = valueTop + value.height + rowPad;
    } else {
      final leftW = width * split - gap;
      final rightW = width * (1 - split) - gap;
      final label = _painter(
        block.label,
        size,
        bold: block.boldLabel,
        align: PrintAlign.left,
        maxWidth: leftW,
      );
      final value = _painter(
        block.value,
        size,
        bold: bold,
        align: block.valueAlign,
        maxWidth: rightW,
        minWidth: flushRight ? rightW : 0,
      );
      paint(label, x, textTop);
      paint(value, x + width * split + gap, textTop);
      y = textTop + math.max(label.height, value.height) + rowPad;
    }

    if (emphasis?.ruleBelow case final style?) {
      y += rowPad;
      ops.add(_ruleOp(x, y, width, ruleT, style));
      y += ruleT;
    }
    return _Laid(ops, y);
  }

  _Laid _layoutRuler(int tickDots, int heightDots) {
    final h = heightDots.toDouble();
    final labelSize = _fontSize(PrintTextScale.small);
    final ops = <_PaintOp>[
      _PaintOp(
        ui.Rect.fromLTWH(0, h - 2, _width.toDouble(), 2),
        (c, dy) => c.drawRect(
          ui.Rect.fromLTWH(0, dy + h - 2, _width.toDouble(), 2),
          ui.Paint()..color = _black,
        ),
      ),
    ];
    for (var dot = 0; dot <= _width; dot += tickDots) {
      final dx = math.min(dot, _width - 1).toDouble();
      final tall = dot % (tickDots * 2) == 0;
      final tickH = tall ? h * 0.6 : h * 0.3;
      ops.add(
        _PaintOp(
          ui.Rect.fromLTWH(dx - 1, h - tickH, 2, tickH),
          (c, dy) => c.drawRect(
            ui.Rect.fromLTWH(dx - 1, dy + h - tickH, 2, tickH),
            ui.Paint()..color = _black,
          ),
        ),
      );
      if (tall && dot > 0 && dot < _width) {
        final label = _painter(
          '$dot',
          labelSize,
          bold: false,
          align: PrintAlign.left,
          maxWidth: tickDots * 2.0,
        );
        final lx = (dx - label.width / 2).clamp(0.0, _width - label.width);
        ops.add(
          _PaintOp(
            ui.Rect.fromLTWH(lx, 0, label.width, label.height),
            (c, dy) => label.paint(c, ui.Offset(lx, dy)),
          ),
        );
      }
    }
    return _Laid(ops, h);
  }

  _PaintOp _ruleOp(
    double x,
    double y,
    double w,
    double t,
    PrintRuleStyle style,
  ) => _PaintOp(
    ui.Rect.fromLTWH(x, y, w, t),
    (c, dy) => _strokeLine(
      c,
      ui.Offset(x, dy + y + t / 2),
      ui.Offset(x + w, dy + y + t / 2),
      t,
      style,
    ),
  );

  // ---------------------------------------------------------------- paint

  TextPainter _painter(
    String text,
    double fontSize, {
    required bool bold,
    required PrintAlign align,
    required double maxWidth,
    double minWidth = 0,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: _black,
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          fontFamily: fontFamily,
          fontFamilyFallback: fontFamilyFallback,
          height: 1.25,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: switch (align) {
        PrintAlign.left => TextAlign.left,
        PrintAlign.center => TextAlign.center,
        PrintAlign.right => TextAlign.right,
      },
      textScaler: TextScaler.noScaling,
    )..layout(minWidth: minWidth, maxWidth: math.max(1, maxWidth));
    return painter;
  }

  /// A copy of [image] with every pixel pure black or pure white: luma
  /// below [threshold] prints. Painted as-is afterwards, so the global
  /// text threshold never touches it.
  Future<ui.Image> _binarize(ui.Image image, int threshold) async {
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    // The caller disposes `image` once this returns, so hand back a clone.
    if (data == null) return image.clone();
    final pixels = data.buffer.asUint8List();
    final out = Uint8List(pixels.length);
    for (var i = 0; i < pixels.length; i += 4) {
      final a = pixels[i + 3];
      // Flatten onto white first: a transparent pixel is paper.
      final r = (pixels[i] * a + 255 * (255 - a)) ~/ 255;
      final g = (pixels[i + 1] * a + 255 * (255 - a)) ~/ 255;
      final b = (pixels[i + 2] * a + 255 * (255 - a)) ~/ 255;
      final luma = (r * 299 + g * 587 + b * 114) ~/ 1000;
      final v = luma < threshold ? 0 : 255;
      out[i] = v;
      out[i + 1] = v;
      out[i + 2] = v;
      out[i + 3] = 255;
    }
    final buffer = await ui.ImmutableBuffer.fromUint8List(out);
    final descriptor = ui.ImageDescriptor.raw(
      buffer,
      width: image.width,
      height: image.height,
      pixelFormat: ui.PixelFormat.rgba8888,
    );
    final codec = await descriptor.instantiateCodec();
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
      descriptor.dispose();
      buffer.dispose();
    }
  }

  double _alignX(PrintAlign align, double x, double width, double w) =>
      switch (align) {
        PrintAlign.left => x,
        PrintAlign.center => x + (width - w) / 2,
        PrintAlign.right => x + width - w,
      };

  void _strokeLine(
    ui.Canvas canvas,
    ui.Offset a,
    ui.Offset b,
    double thickness,
    PrintRuleStyle style,
  ) {
    final paint = ui.Paint()
      ..color = _black
      ..strokeWidth = thickness
      ..style = ui.PaintingStyle.stroke;
    if (style == PrintRuleStyle.solid) {
      canvas.drawLine(a, b, paint);
      return;
    }
    _dashed(
      canvas,
      ui.Path()
        ..moveTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy),
      paint,
    );
  }

  void _strokeRRect(
    ui.Canvas canvas,
    ui.Rect rect,
    double radius,
    PrintRuleStyle style,
  ) {
    final paint = ui.Paint()
      ..color = _black
      ..strokeWidth = 2 * _scale
      ..style = ui.PaintingStyle.stroke;
    final path = ui.Path()
      ..addRRect(ui.RRect.fromRectAndRadius(rect, ui.Radius.circular(radius)));
    if (style == PrintRuleStyle.solid) {
      canvas.drawPath(path, paint);
    } else {
      _dashed(canvas, path, paint);
    }
  }

  /// 6-on / 4-off dots at 58 mm — long enough to survive thresholding.
  void _dashed(ui.Canvas canvas, ui.Path path, ui.Paint paint) {
    final dash = 6 * _scale;
    final gap = 4 * _scale;
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        final next = math.min(d + dash, metric.length);
        canvas.drawPath(metric.extractPath(d, next), paint);
        d += dash + gap;
      }
    }
  }

  // ---------------------------------------------------------------- images

  /// Every picture the document wants, with the box it is fitted into and
  /// the threshold it is binarised at.
  Iterable<_ImageSlot> _imageSlots(List<PrintBlock> blocks) sync* {
    final contentWidth = _width - 2 * sidePaddingDots;
    for (final block in blocks) {
      switch (block) {
        case PrintImage(
          :final source,
          :final heightDots,
          :final maxWidthFraction,
          :final threshold,
        ):
          yield _ImageSlot(
            source,
            maxWidth: math.max(1, (contentWidth * maxWidthFraction).floor()),
            maxHeight: math.max(1, heightDots),
            threshold: threshold,
          );
        case PrintImageRow(
          :final left,
          :final right,
          :final boxDots,
          :final threshold,
        ):
          for (final source in [left, right]) {
            if (source != null) {
              yield _ImageSlot(
                source,
                maxWidth: math.max(1, boxDots),
                maxHeight: math.max(1, boxDots),
                threshold: threshold,
              );
            }
          }
        case PrintBox(:final children):
          yield* _imageSlots(children);
        case PrintText() ||
            PrintKeyValue() ||
            PrintRule() ||
            PrintSpacer() ||
            PrintRuler():
          break;
      }
    }
  }

  static Future<ui.Image?> _defaultResolver(
    PrintImageSource source, {
    required int maxWidth,
    required int maxHeight,
  }) async {
    switch (source) {
      case PrintAssetImage(:final path):
        return rasterizeKitVisual(
          KitVisual.asset(path: path, size: maxHeight.toDouble()),
          maxWidth: maxWidth,
          maxHeight: maxHeight,
        );
      case PrintNetworkImage(:final url):
        return rasterizeKitVisual(
          KitVisual.network(url: url, size: maxHeight.toDouble()),
          maxWidth: maxWidth,
          maxHeight: maxHeight,
        );
      case PrintRgbaImage(:final rgba, :final width, :final height):
        final buffer = await ui.ImmutableBuffer.fromUint8List(rgba);
        final descriptor = ui.ImageDescriptor.raw(
          buffer,
          width: width,
          height: height,
          pixelFormat: ui.PixelFormat.rgba8888,
        );
        final codec = await descriptor.instantiateCodec(
          targetWidth: math.min(width, maxWidth),
          targetHeight: math.min(height, maxHeight),
        );
        try {
          return (await codec.getNextFrame()).image;
        } finally {
          codec.dispose();
          descriptor.dispose();
          buffer.dispose();
        }
    }
  }
}

/// What [PrintRasterizer.render] produces.
final class PrintRaster {
  const PrintRaster({required this.bands, required this.rows});

  final List<Uint8List> bands;
  final int rows;
}

final class _ImageSlot {
  const _ImageSlot(
    this.source, {
    required this.maxWidth,
    required this.maxHeight,
    required this.threshold,
  });

  final PrintImageSource source;
  final int maxWidth;
  final int maxHeight;
  final int threshold;
}

final class _Laid {
  const _Laid(this.ops, this.height);

  final List<_PaintOp> ops;
  final double height;
}

/// One thing to draw, with its bounds in document coordinates so a slice
/// paints only what overlaps it. [paint] gets the canvas and the op's own
/// y offset (already in document space); the canvas is translated per slice.
final class _PaintOp {
  const _PaintOp(this.bounds, this._paint, [this.dy = 0]);

  final ui.Rect bounds;
  final void Function(ui.Canvas canvas, double dy) _paint;
  final double dy;

  void paint(ui.Canvas canvas) => _paint(canvas, dy);

  _PaintOp shifted(double by) =>
      _PaintOp(bounds.shift(ui.Offset(0, by)), _paint, dy + by);
}

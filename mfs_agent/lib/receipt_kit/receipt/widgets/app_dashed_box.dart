import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// A rounded box with a dashed outline and, optionally, a vertical dashed
/// divider at [dividerFraction] of the width spanning the box interior.
///
/// Drawn with `PathMetric.extractPath`, so the dashes follow the corners;
/// ported from Tap Agent's receipt renderer. Pure Flutter.
class AppDashedBox extends StatelessWidget {
  const AppDashedBox({
    required this.child,
    required this.color,
    super.key,
    this.radius = 10,
    this.strokeWidth = 1.2,
    this.dash = 4,
    this.gap = 3,
    this.padding = EdgeInsets.zero,
    this.dividerFraction,
    this.dividerInset = 0,
  });

  final Widget child;
  final Color color;
  final double radius;
  final double strokeWidth;
  final double dash;
  final double gap;

  /// Inside the outline, around [child].
  final EdgeInsetsGeometry padding;

  /// `0.5` draws a vertical dashed line down the middle; `null` draws none.
  final double? dividerFraction;

  /// Vertical gap between the outline and the divider's ends.
  final double dividerInset;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: AppDashedBoxPainter(
        color: color,
        radius: radius,
        strokeWidth: strokeWidth,
        dash: dash,
        gap: gap,
        dividerFraction: dividerFraction,
        dividerInset: dividerInset,
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class AppDashedBoxPainter extends CustomPainter {
  const AppDashedBoxPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
    required this.dash,
    required this.gap,
    this.dividerFraction,
    this.dividerInset = 0,
  });

  final Color color;
  final double radius;
  final double strokeWidth;
  final double dash;
  final double gap;
  final double? dividerFraction;
  final double dividerInset;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    // Inset by half the stroke so the outline is not clipped at the edges.
    final rect = Rect.fromLTWH(
      0,
      0,
      size.width,
      size.height,
    ).deflate(strokeWidth / 2);
    final outline = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    drawDashedPath(canvas, outline, paint, dash: dash, gap: gap);

    final fraction = dividerFraction;
    if (fraction != null) {
      final x = size.width * fraction;
      final divider = Path()
        ..moveTo(x, dividerInset)
        ..lineTo(x, size.height - dividerInset);
      drawDashedPath(canvas, divider, paint, dash: dash, gap: gap);
    }
  }

  /// Strokes [path] as dashes of [dash] long with [gap] between them.
  static void drawDashedPath(
    Canvas canvas,
    Path path,
    Paint paint, {
    required double dash,
    required double gap,
  }) {
    for (final ui.PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(AppDashedBoxPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.strokeWidth != strokeWidth ||
      old.dash != dash ||
      old.gap != gap ||
      old.dividerFraction != dividerFraction ||
      old.dividerInset != dividerInset;
}

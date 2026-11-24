import 'package:flutter/material.dart';

import 'kit_tokens.dart';

const double _notchRadius = 10;

/// A card torn in two: [top], a notched dashed perforation, [bottom]; the
/// stand-in for Merchant's `TicketCard`.
///
/// Three vertical parts, so the cut-outs are transparent on any background.
/// Flat, and every colour fixed: it never reads the theme.
class KitTicketCard extends StatelessWidget {
  const KitTicketCard({required this.top, required this.bottom, super.key});

  final Widget top;
  final Widget bottom;

  static const Color _color = KitColors.whiteIce;
  static const Radius _corner = Radius.circular(12);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: const BoxDecoration(
            color: _color,
            borderRadius: BorderRadius.only(
              topLeft: _corner,
              topRight: _corner,
            ),
          ),
          child: top,
        ),
        const _NotchedDashedDivider(),
        DecoratedBox(
          decoration: const BoxDecoration(
            color: _color,
            borderRadius: BorderRadius.only(
              bottomLeft: _corner,
              bottomRight: _corner,
            ),
          ),
          child: bottom,
        ),
      ],
    );
  }
}

/// The perforation: a strip of the card colour with a semicircle cut out of
/// each edge and a dashed line between them. The strip is painted then
/// clipped, so the cut-outs are real transparency.
class _NotchedDashedDivider extends StatelessWidget {
  const _NotchedDashedDivider();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: _notchRadius * 2,
      child: ClipPath(
        clipper: _NotchClipper(),
        child: CustomPaint(painter: _DashPainter(), child: SizedBox.expand()),
      ),
    );
  }
}

class _NotchClipper extends CustomClipper<Path> {
  const _NotchClipper();

  @override
  Path getClip(Size size) {
    final centreY = size.height / 2;
    return Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      Path()
        ..addOval(
          Rect.fromCircle(center: Offset(0, centreY), radius: _notchRadius),
        )
        ..addOval(
          Rect.fromCircle(
            center: Offset(size.width, centreY),
            radius: _notchRadius,
          ),
        ),
    );
  }

  @override
  bool shouldReclip(_NotchClipper oldClipper) => false;
}

class _DashPainter extends CustomPainter {
  const _DashPainter();

  static const double _dashWidth = 6;
  static const double _dashGap = 4;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = KitTicketCard._color);

    final paint = Paint()
      ..color = KitColors.outlineVariant
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    final y = size.height / 2;
    final end = size.width - _notchRadius - _dashGap;
    var x = _notchRadius + _dashGap;
    while (x < end) {
      canvas.drawLine(
        Offset(x, y),
        Offset((x + _dashWidth).clamp(x, end), y),
        paint,
      );
      x += _dashWidth + _dashGap;
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => false;
}

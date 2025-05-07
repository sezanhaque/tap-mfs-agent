import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A responsive tile button with spring animation and haptic feedback.
///
/// Supports tap interaction.
///
/// Features:
/// - Tap → shrink + light haptic.
class InteractiveTileButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final Duration duration;
  final double scale;

  const InteractiveTileButton(
      {required this.child,
      required this.onTap,
      this.duration = const Duration(milliseconds: 250),
      this.scale = 0.95,
      super.key});

  @override
  State<InteractiveTileButton> createState() => _InteractiveTileButtonState();
}

class _InteractiveTileButtonState extends State<InteractiveTileButton> {
  double _scale = 1.0;

  // Shrink
  void _onTapDown(TapDownDetails details) {
    setState(() {
      _scale = widget.scale;
    });
  }

  // Expand to original size
  void _onTapUp(TapUpDetails details) async {
    setState(() {
      _scale = 1.0;
    });

    await HapticFeedback.lightImpact();

    widget.onTap();
  }

  // Expand to original size
  void _onTapCancel() {
    setState(() {
      _scale = 1.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedScale(
        scale: _scale,
        duration: widget.duration,
        curve: Curves.elasticOut,
        child: AnimatedContainer(
          duration: widget.duration,
          curve: Curves.easeOut,
          child: widget.child,
        ),
      ),
    );
  }
}

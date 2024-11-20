import 'dart:developer';

import 'package:flutter/material.dart';

/// Animated progress indicator widget.
///
/// This widget is used to show a progress indicator that animates.
///
/// The animation is controlled by an animation controller that repeats the animation.
///
/// The onCompleted callback is called when the animation completes.
///
/// The widget can be used as follows:
///
/// ```
/// AnimatedProgressIndicator(
///   onCompleted: () {
///     // Do something when the animation completes
///   },
/// )
/// ```
class AnimatedProgressIndicator extends StatefulWidget {
  final VoidCallback? onCompleted;

  AnimatedProgressIndicator({this.onCompleted});

  @override
  _AnimatedProgressIndicatorState createState() =>
      _AnimatedProgressIndicatorState();
}

class _AnimatedProgressIndicatorState extends State<AnimatedProgressIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    log("AnimatedProgressIndicator initState");
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    )..repeat();
  }

  @override
  void didUpdateWidget(covariant AnimatedProgressIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onCompleted != null) {
      _controller.forward().then((_) {
        widget.onCompleted!();
      });
    }
  }

  @override
  void dispose() {
    log("AnimatedProgressIndicator dispose");
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
      builder: (context, child) {
        return Transform.rotate(
          angle: _controller.value * 2 * 3.141592653589793,
          child: CircularProgressIndicator(),
        );
      },
    );
  }
}

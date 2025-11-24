import 'package:flutter/material.dart';

class CustomIconButton extends StatelessWidget {
  final IconData? icon;
  final AlignmentGeometry alignment;
  final Color color;
  final double size;
  final VoidCallback? onPressed;

  const CustomIconButton({
    this.icon,
    this.alignment = Alignment.centerLeft,
    this.color = Colors.black,
    this.size = 24,
    this.onPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      iconSize: size,
      padding: EdgeInsets.zero,
      alignment: alignment,
      icon: Icon(icon),
      color: color,
      onPressed: onPressed,
    );
  }
}

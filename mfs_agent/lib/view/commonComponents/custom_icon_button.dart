import 'package:flutter/material.dart';

class CustomIconButton extends StatelessWidget {
  IconData icon;
  AlignmentGeometry alignment;
  Color color;
  double size;

  CustomIconButton({
    this.icon,
    this.alignment = Alignment.centerLeft,
    this.color = Colors.black,
    this.size = 24,
    Key key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return IconButton(
      //splashRadius: 50,
      iconSize: size,
      padding: EdgeInsets.zero,
      alignment: alignment,
      icon: Icon(icon),
      color: color,
      onPressed: () {
        Navigator.pop(context);
      },
    );
  }
}

import 'package:flutter/material.dart';

class CustomIconButton extends StatelessWidget {
  IconData icon;

  CustomIconButton({
    this.icon,
    Key key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return IconButton(
      padding: EdgeInsets.zero,
      alignment: Alignment.centerLeft,
      icon: Icon(icon),
      onPressed: () {
        Navigator.pop(context);
      },
    );
  }
}

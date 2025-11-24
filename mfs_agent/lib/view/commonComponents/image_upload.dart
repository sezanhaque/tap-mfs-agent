import 'package:flutter/material.dart';

import 'footer_button.dart';

class ImageUpload extends StatelessWidget {
  final String? btnText;
  final IconData? icon;
  final Color? bgColor;
  final VoidCallback? onClick;

  const ImageUpload({
    this.onClick,
    this.btnText,
    this.bgColor,
    this.icon,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: bgColor,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 30, bottom: 10),
            child: Icon(icon, size: 40, color: Colors.white),
          ),
          Padding(
            padding: EdgeInsets.all(10),
            child: FooterButton(
              color: Colors.white,
              textColor: Colors.black,
              splashColor: bgColor,
              title: btnText,
              onPress: onClick,
            ),
          ),
        ],
      ),
    );
  }
}

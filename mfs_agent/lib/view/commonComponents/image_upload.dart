import 'package:flutter/material.dart';

import 'footer_button.dart';

class ImageUpload extends StatelessWidget {
  String? btnText;
  IconData? icon;
  Color? bgColor;
  Function? onClick;

  ImageUpload({
    this.onClick,
    this.btnText,
    this.bgColor,
    this.icon,
    Key? key,
  }) : super(key: key);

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
            child: Icon(
              icon,
              size: 40,
              color: Colors.white,
            ),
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

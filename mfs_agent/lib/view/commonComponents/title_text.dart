import 'package:flutter/material.dart';

class TitleText extends StatelessWidget {
  final Color? color;
  final String? text;
  final double fontSize;
  final FontWeight fontWeight;
  final TextAlign textAlign;
  final String fontFamily;
  final double fontHeight;
  final Function? onPress;

  const TitleText({
    Key? key,
    this.color = Colors.black,
    this.text,
    this.fontSize = 16.0,
    this.fontWeight = FontWeight.normal,
    this.textAlign = TextAlign.left,
    this.fontFamily = 'roboto',
    this.fontHeight = 1.5,
    this.onPress = null,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPress as void Function()?,
      child: Text(text!,
          textAlign: this.textAlign,
          style: TextStyle(
            fontSize: fontSize,
            color: color,
            fontFamily: fontFamily,
            fontWeight: fontWeight,
            height: fontHeight,
          )),
    );
  }
}

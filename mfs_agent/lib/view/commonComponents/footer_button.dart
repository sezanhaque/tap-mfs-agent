import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:flutter/material.dart';

class FooterButton extends StatelessWidget {
  final String? title;
  final double fontSize;
  final FontWeight fontWeight;
  final Color color;
  final Color? borderColor;
  final Color textColor;
  final Color disableColor;
  final Color? splashColor;
  final double borderRadious;
  final Function? onPress;

  const FooterButton(
      {Key? key,
      required this.title,
      this.fontSize = BtnFontSize,
      this.fontWeight = FontWeight.w400,
      this.color = PrimaryColor,
      this.borderColor = null,
      this.textColor = BtnTextColor,
      this.disableColor = BtnDisableColor,
      this.splashColor = PrimaryColor,
      this.borderRadious = BtnBorderRadious,
      this.onPress = null})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return MaterialButton(
        splashColor: splashColor,
        height: SizeConfig.screenHeight! * BtnHeight,
        minWidth: double.infinity,
        disabledColor: BtnDisableColor,
        disabledTextColor: textColor,
        color: color,
        textColor: textColor,
        shape: RoundedRectangleBorder(
          side: borderColor != null
              ? BorderSide(
                  color: borderColor!, width: 1, style: BorderStyle.solid)
              : BorderSide.none,
          borderRadius: BorderRadius.circular(borderRadious),
        ),
        child: Text(
          title!,
          style: TextStyle(fontSize: fontSize, fontWeight: fontWeight),
        ),
        onPressed: onPress as void Function()?);
  }
}

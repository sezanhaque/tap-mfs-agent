import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/view/commonComponents/title_text.dart';
import 'package:flutter/material.dart';

class CustomRaisedButton extends StatelessWidget {
  String text;
  Function? onTap;

  CustomRaisedButton({
    this.text = '',
    this.onTap,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ElevatedButton(
          style: ButtonStyle(
            visualDensity: VisualDensity.compact,
            padding: WidgetStateProperty.all<EdgeInsets>(
                EdgeInsets.symmetric(horizontal: 25)),
            elevation: WidgetStateProperty.all<double>(1),
            foregroundColor: WidgetStateProperty.all<Color>(
                Theme.of(context).primaryColor),
            backgroundColor: WidgetStateProperty.all<Color>(Colors.white),
            shape: WidgetStateProperty.all<RoundedRectangleBorder>(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
                side: BorderSide(color: PrimaryColor),
              ),
            ),
          ),
          onPressed: onTap as void Function()?,
          child: TitleText(
            text: text,
            color: PrimaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

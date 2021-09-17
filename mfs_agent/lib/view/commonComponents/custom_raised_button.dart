import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/view/commonComponents/title_text.dart';

class CustomRaisedButton extends StatelessWidget {
  String text;
  Function onTap;

  CustomRaisedButton({
    this.text = '',
    this.onTap,
    Key key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        RaisedButton(
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.symmetric(horizontal: 25),
          onPressed: onTap,
          elevation: 1,
          textColor: Theme.of(context).primaryColor,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
              side: BorderSide(color: PrimaryColor)),
          child: TitleText(
              text: text,
              color: PrimaryColor,
              fontWeight: FontWeight.bold,
              fontSize: 12),
          color: Colors.white,
        ),
      ],
    );
  }
}

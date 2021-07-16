import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';

class ShadowedTextField extends StatefulWidget {
  String hintText;
  Function onChange;

  ShadowedTextField({
    this.hintText,
    this.onChange,
    Key key,
  }) : super(key: key);

  @override
  _ShadowedTextFieldState createState() => _ShadowedTextFieldState();
}

class _ShadowedTextFieldState extends State<ShadowedTextField> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: SizeConfig.screenHeight * TextFeildHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(TextFieldBorderRadious),
          bottom: Radius.circular(TextFieldBorderRadious),
        ),
        boxShadow: [
          BoxShadow(
            color: TextFieldBorderColor.withOpacity(.5),
            blurRadius: 1,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: TextField(
        //keyboardAppearance: Brightness.dark,
        controller: TextEditingController(),
        keyboardType: TextInputType.number,
        cursorColor: Colors.black,
        style: TextFieldTextStyle,
        obscureText: false,
        decoration: InputDecoration(
            filled: true,
            fillColor: TextFieldFillColor,
            hintText: widget.hintText,
            hintStyle: TextFieldPlaceholderStyle,
            contentPadding: EdgeInsets.symmetric(
                vertical: TextfieldVerticalPadding,
                horizontal: TextfieldHorizontalPadding),
            focusedBorder: TextFieldInputBorder(),
            enabledBorder: TextFieldInputBorder(),
            suffixIcon: Icon(
              Icons.error,
              color: ErrorColor,
            )),
        onChanged: widget.onChange,
      ),
    );
  }
}

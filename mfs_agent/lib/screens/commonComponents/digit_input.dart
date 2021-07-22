import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';

class DigitInput extends StatefulWidget {
  double width;
  double height;
  TextEditingController ctrl;
  TextEditingController currentCtrl;
  FocusNode focusNode;
  Function(String) onChange;
  Function onTap;

  DigitInput({
    this.width = 50,
    this.height = 50,
    this.ctrl,
    this.currentCtrl,
    this.focusNode,
    this.onChange,
    this.onTap,
    Key key,
  }) : super(key: key);

  @override
  _DigitInputState createState() => _DigitInputState();
}

class _DigitInputState extends State<DigitInput> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      width: widget.width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(TextFieldBorderRadious),
          bottom: Radius.circular(TextFieldBorderRadious),
        ),
        boxShadow: [
          BoxShadow(
            color: RadiusColor.withOpacity(.5),
            spreadRadius: .5,
            blurRadius: 1,
            offset: const Offset(1, 1),
          ),
        ],
      ),
      child: TextField(
        controller: widget.ctrl,
        autofocus: true,
        keyboardType: TextInputType.number,
        cursorColor: Colors.black,
        style: TextStyle(
            color: Colors.black, fontSize: 22, fontWeight: FontWeight.w400),
        obscureText: false,
        decoration: InputDecoration(
          filled: true,
          fillColor: TextFieldFillColor,
          hintText: '',
          hintStyle: TextFieldPlaceholderStyle,
          contentPadding: EdgeInsets.only(
              left: widget.width / 3, top: widget.height / 2 + 2),
          focusedBorder: TextFieldInputBorder(),
          enabledBorder: TextFieldInputBorder(),
        ),
        inputFormatters: [
          LengthLimitingTextInputFormatter(1),
          FilteringTextInputFormatter.digitsOnly
        ],
        onChanged: widget.onChange,
        onTap: widget.onTap,
        focusNode: widget.focusNode,
      ),
    );
  }
}

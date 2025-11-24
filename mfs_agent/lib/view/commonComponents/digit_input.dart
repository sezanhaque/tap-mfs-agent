import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DigitInput extends StatefulWidget {
  final double width;
  final double height;
  final TextEditingController? ctrl;
  final TextEditingController? currentCtrl;
  final FocusNode? focusNode;
  final Function(String)? onChange;
  final VoidCallback? onTap;
  final bool obscureText;

  const DigitInput({
    this.width = 50,
    this.height = 50,
    this.ctrl,
    this.currentCtrl,
    this.focusNode,
    this.onChange,
    this.onTap,
    this.obscureText = false,
    super.key,
  });

  @override
  DigitInputState createState() => DigitInputState();
}

class DigitInputState extends State<DigitInput> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      width: widget.width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(TextFieldBorderRadius),
          bottom: Radius.circular(TextFieldBorderRadius),
        ),
        boxShadow: [
          BoxShadow(
            color: RadiusColor.withValues(alpha: .5),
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
          color: Colors.black,
          fontSize: 22,
          fontWeight: FontWeight.w400,
        ),
        obscureText: widget.obscureText,
        decoration: InputDecoration(
          filled: true,
          fillColor: TextFieldFillColor,
          hintText: '',
          hintStyle: TextFieldPlaceholderStyle,
          contentPadding: EdgeInsets.only(
            left: widget.obscureText ? widget.width / 2.5 : widget.width / 3,
            top: widget.height / 2 + 2,
          ),
          focusedBorder: TextFieldInputBorder(),
          enabledBorder: TextFieldInputBorder(),
        ),
        inputFormatters: [
          LengthLimitingTextInputFormatter(1),
          FilteringTextInputFormatter.digitsOnly,
        ],
        onChanged: widget.onChange,
        onTap: widget.onTap,
        focusNode: widget.focusNode,
      ),
    );
  }
}

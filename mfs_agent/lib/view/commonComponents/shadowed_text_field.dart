import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/ui_utils.dart';

class ShadowedTextField extends StatefulWidget {
  String hintText;
  Function onChange;
  TextEditingController ctrl;
  FocusNode focusNode;
  TextInputType keyboardType;
  bool isError;
  bool canEdit;
  bool autofocus;
  Function validator;
  String formControlName;
  String suffixIconPath;

  ShadowedTextField({
    this.hintText,
    this.onChange,
    this.ctrl,
    this.focusNode,
    this.keyboardType = TextInputType.number,
    this.isError = false,
    this.canEdit = true,
    this.autofocus = false,
    this.validator,
    this.formControlName = '',
    this.suffixIconPath,
    Key key,
  }) : super(key: key);

  @override
  _ShadowedTextFieldState createState() => _ShadowedTextFieldState();
}

class _ShadowedTextFieldState extends State<ShadowedTextField> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: 50,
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
        ),
        FormBuilderTextField(
          name: widget.formControlName,
          validator: widget.validator,
          autofocus: widget.autofocus,
          //keyboardAppearance: Brightness.dark,
          controller: widget.ctrl,
          focusNode: widget.focusNode,
          keyboardType: widget.keyboardType,
          cursorColor: Colors.black,
          style: TextFieldTextStyle,
          obscureText: false,
          enabled: widget.canEdit,
          readOnly: !widget.canEdit,

          decoration: InputDecoration(
            filled: true,
            fillColor: TextFieldFillColor,
            hintText: widget.hintText,
            hintStyle: TextFieldPlaceholderStyle,
            border: TextFieldInputBorder(),
            contentPadding: EdgeInsets.symmetric(
                vertical: TextfieldVerticalPadding,
                horizontal: TextfieldHorizontalPadding),
            focusedBorder: TextFieldInputBorder(),
            enabledBorder: TextFieldInputBorder(),
            focusedErrorBorder: TextFieldInputBorder(),
            errorBorder: TextFieldInputBorder(),
            suffixIcon: widget.isError
                ? Icon(
                    Icons.error,
                    color: ErrorColor,
                  )
                : widget.suffixIconPath != null
                    ? Image(
                        image: AssetImage(widget.suffixIconPath),
                      )
                    : SizedBox.shrink(),
          ),
          onChanged: widget.onChange,
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_svg/svg.dart';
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
  String labelText;
  String errorText;
  GlobalKey<FormBuilderState> formKey = null;
  int maxLength;
  List<TextInputFormatter> inputFormatters;
  ShadowedTextField({
    this.formKey,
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
    this.inputFormatters,
    this.maxLength,
    this.labelText,
    this.errorText,
    Key key,
  }) : super(key: key);

  @override
  _ShadowedTextFieldState createState() => _ShadowedTextFieldState();
}

class _ShadowedTextFieldState extends State<ShadowedTextField> {
  formFieldOnChange(String value) {
    if (widget.formKey != null &&
        widget.formKey.currentState.fields[widget.formControlName].hasError) {
      widget.formKey.currentState.fields[widget.formControlName].reset();
      widget.formKey.currentState.fields[widget.formControlName]
          .didChange(value);
      widget.isError = false;
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        inputShadowBox(),
        FormBuilderTextField(
          maxLength: widget.maxLength,
          inputFormatters: widget.inputFormatters,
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
            errorText: widget.errorText,
            counterText: "",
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
                    ? SvgPicture.asset(
                        widget.suffixIconPath,
                        fit: BoxFit.scaleDown,
                      )
                    // Image(
                    //             image: AssetImage(widget.suffixIconPath),
                    //           )
                    : SizedBox.shrink(),
          ),
          onChanged: widget.onChange ?? formFieldOnChange,
        ),
      ],
    );
  }
}

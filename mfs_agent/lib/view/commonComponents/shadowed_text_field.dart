import 'dart:ffi';

import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_svg/svg.dart';

class ShadowedTextField extends StatefulWidget {
  String? hintText;
  Function? onChange;
  TextEditingController? ctrl;
  FocusNode? focusNode;
  TextInputType keyboardType;
  bool? isError;
  bool canEdit;
  bool autofocus;
  Function? validator;
  String formControlName;
  String? suffixIconPath;
  String? labelText;
  String? errorText;
  Function? suffixIconOnTap;
  GlobalKey<FormBuilderState>? formKey = null;
  int? maxLength;
  bool obscureText;
  List<TextInputFormatter>? inputFormatters;
  double cursorHeight;
  ShadowedTextField({
    this.formKey,
    this.hintText,
    this.onChange,
    this.ctrl,
    this.focusNode,
    this.keyboardType = TextInputType.number,
    this.isError = null,
    this.canEdit = true,
    this.autofocus = false,
    this.validator,
    this.formControlName = '',
    this.suffixIconPath,
    this.inputFormatters,
    this.maxLength,
    this.labelText,
    this.errorText,
    this.obscureText = false,
    this.suffixIconOnTap,
    this.cursorHeight = Dimensions.FONT_SIZE_DEFAULT,
    Key? key,
  }) : super(key: key);

  @override
  _ShadowedTextFieldState createState() => _ShadowedTextFieldState();
}

class _ShadowedTextFieldState extends State<ShadowedTextField> {
  formFieldOnChange(String? value) {
    if (value == null) return;

    widget.ctrl!.value = TextEditingValue(
      text: value,
      selection: TextSelection(
        baseOffset: value.length,
        extentOffset: value.length,
      ),
    );

    if (widget.formKey != null &&
        widget
            .formKey!.currentState!.fields[widget.formControlName]!.hasError) {
      widget.formKey!.currentState!.fields[widget.formControlName]!.reset();
      widget.formKey!.currentState!.fields[widget.formControlName]!
          .didChange(value);
      widget.isError = false;
      setState(() {});
    }
  }

  bool? checkFieldHasError() {
    if (widget.formKey != null) {
      if (widget.formKey!.currentState != null &&
          widget.formKey!.currentState!.fields
              .containsKey(widget.formControlName)) {
        return widget
            .formKey?.currentState?.fields[widget.formControlName]?.hasError;
      }
    }

    return false;
  }

  bool? getSuffixIcon() {
    if (widget.isError == null) {
      return checkFieldHasError();
    } else {
      return widget.isError;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        inputShadowBox(),
        FormBuilderTextField(
          cursorHeight: widget.cursorHeight,
          maxLength: widget.maxLength,
          inputFormatters: widget.inputFormatters,
          name: widget.formControlName,
          validator: widget.validator as String? Function(String?)?,
          autofocus: widget.autofocus,
          //keyboardAppearance: Brightness.dark,
          controller: widget.ctrl,
          focusNode: widget.focusNode,
          keyboardType: widget.keyboardType,
          cursorColor: Colors.black,
          style: TextFieldTextStyle,
          obscureText: widget.obscureText,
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
            focusedErrorBorder: TextFieldInputBorder(color: ErrorColor),
            errorBorder: TextFieldInputBorder(color: ErrorColor),
            suffixIcon: getSuffixIcon()!
                ? Icon(
                    Icons.error,
                    color: ErrorColor,
                  )
                : widget.suffixIconPath != null
                    ? GestureDetector(
                        onTap: () {
                          if (widget.suffixIconOnTap != null)
                            widget.suffixIconOnTap!();
                        },
                        child: SvgPicture.asset(
                          widget.suffixIconPath!,
                          fit: BoxFit.scaleDown,
                        ),
                      )
                    // Image(
                    //             image: AssetImage(widget.suffixIconPath),
                    //           )
                    : SizedBox.shrink(),
          ),
          onChanged:
              widget.onChange as void Function(String?)? ?? formFieldOnChange,
        ),
      ],
    );
  }
}

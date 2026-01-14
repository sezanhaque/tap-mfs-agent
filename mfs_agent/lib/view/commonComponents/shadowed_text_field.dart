import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_svg/svg.dart';

class ShadowedTextField extends StatefulWidget {
  final String? hintText;
  final Function? onChange;
  final TextEditingController? ctrl;
  final FocusNode? focusNode;
  final TextInputType keyboardType;
  bool? isError;
  final bool canEdit;
  final bool autofocus;
  final Function? validator;
  final String formControlName;
  final String? suffixIconPath;
  final String? labelText;
  final String? errorText;
  final VoidCallback? suffixIconOnTap;
  final GlobalKey<FormBuilderState>? formKey;
  final int? maxLength;
  final bool obscureText;
  final List<TextInputFormatter>? inputFormatters;
  final double cursorHeight;
  final Function? onEditingComplete;

  ShadowedTextField({
    this.formKey,
    this.hintText,
    this.onChange,
    this.ctrl,
    this.focusNode,
    this.keyboardType = TextInputType.number,
    this.isError,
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
    this.onEditingComplete,
    super.key,
  });

  @override
  ShadowedTextFieldState createState() => ShadowedTextFieldState();
}

class ShadowedTextFieldState extends State<ShadowedTextField> {
  void formFieldOnChange(String? value) {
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
            .formKey!
            .currentState!
            .fields[widget.formControlName]!
            .hasError) {
      widget.formKey!.currentState!.fields[widget.formControlName]!.reset();
      widget.formKey!.currentState!.fields[widget.formControlName]!.didChange(
        value,
      );
      widget.isError = false;
      setState(() {});
    }
  }

  bool? checkFieldHasError() {
    if (widget.formKey != null) {
      if (widget.formKey!.currentState != null &&
          widget.formKey!.currentState!.fields.containsKey(
            widget.formControlName,
          )) {
        return widget
            .formKey
            ?.currentState
            ?.fields[widget.formControlName]
            ?.hasError;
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
              horizontal: TextfieldHorizontalPadding,
            ),
            focusedBorder: TextFieldInputBorder(),
            enabledBorder: TextFieldInputBorder(),
            focusedErrorBorder: TextFieldInputBorder(color: ErrorColor),
            errorBorder: TextFieldInputBorder(color: ErrorColor),
            suffixIcon: getSuffixIcon()!
                ? Icon(Icons.error, color: ErrorColor)
                : widget.suffixIconPath != null
                ? GestureDetector(
                    onTap: () {
                      if (widget.suffixIconOnTap != null) {
                        widget.suffixIconOnTap!();
                      }
                    },
                    child: SvgPicture.asset(
                      widget.suffixIconPath!,
                      fit: BoxFit.scaleDown,
                    ),
                  )
                : SizedBox.shrink(),
          ),
          onChanged:
              widget.onChange as void Function(String?)? ?? formFieldOnChange,
          onEditingComplete: widget.onEditingComplete as void Function()?,
        ),
      ],
    );
  }
}

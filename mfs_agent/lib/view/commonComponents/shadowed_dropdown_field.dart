import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

class ShadowedDropDownField extends StatefulWidget {
  final List<DropdownMenuItem<String>>? list;
  final String? hintText;
  final Function? onChange;
  final TextEditingController? ctrl;
  final FocusNode? focusNode;
  final TextInputType keyboardType;
  final bool? isError;
  final double width;
  final String? value;
  final Function? validator;
  final String? formControlName;
  final Widget? icon;

  const ShadowedDropDownField({
    this.value,
    this.list,
    this.hintText,
    this.onChange,
    this.ctrl,
    this.focusNode,
    this.width = double.infinity,
    this.keyboardType = TextInputType.number,
    this.isError = false,
    this.formControlName,
    this.validator,
    this.icon,
    super.key,
  });

  @override
  ShadowedDropDownFieldState createState() => ShadowedDropDownFieldState();
}

class ShadowedDropDownFieldState extends State<ShadowedDropDownField> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      child: Stack(
        children: [
          inputShadowBox(),
          FormBuilderDropdown(
            name: widget.formControlName ?? "",
            initialValue: widget.value,
            //keyboardAppearance: Brightness.dark,
            focusNode: widget.focusNode,
            style: TextFieldTextStyle,
            icon: widget.icon,
            decoration: InputDecoration(
              filled: true,
              fillColor: TextFieldFillColor,
              hintText: widget.hintText,
              hintStyle: TextFieldPlaceholderStyle,
              border: TextFieldInputBorder(),
              contentPadding: EdgeInsets.symmetric(
                vertical: DropdownVerticalPadding,
                horizontal: TextfieldHorizontalPadding,
              ),
              focusedBorder: TextFieldInputBorder(),
              enabledBorder: TextFieldInputBorder(),
              focusedErrorBorder: TextFieldInputBorder(color: ErrorColor),
              errorBorder: TextFieldInputBorder(color: ErrorColor),
            ),
            onChanged: widget.onChange as void Function(String?)?,
            items: widget.list!,
            validator: widget.validator as String? Function(String?)?,
          ),
        ],
      ),
    );
  }
}

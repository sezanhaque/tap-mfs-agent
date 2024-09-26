import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

class ShadowedDropDownField extends StatefulWidget {
  List<DropdownMenuItem<String>>? list;
  String? hintText;
  Function? onChange;
  TextEditingController? ctrl;
  FocusNode? focusNode;
  TextInputType keyboardType;
  bool? isError;
  double width;
  String? value;
  Function? validator;
  String? formControlName;
  Widget? icon;

  ShadowedDropDownField({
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
    Key? key,
  }) : super(key: key);

  @override
  _ShadowedDropDownFieldState createState() => _ShadowedDropDownFieldState();
}

class _ShadowedDropDownFieldState extends State<ShadowedDropDownField> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      child: Stack(
        children: [
          inputShadowBox(),
          FormBuilderDropdown(
            name: widget.formControlName ?? "",
            // itemHeight: 200,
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
                  horizontal: TextfieldHorizontalPadding),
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

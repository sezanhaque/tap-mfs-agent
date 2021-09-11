import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:mfs_agent/helper/ui_utils.dart';

class ShadowedDropDownField extends StatefulWidget {
  List<DropdownMenuItem<String>> list;
  String hintText;
  Function onChange;
  TextEditingController ctrl;
  FocusNode focusNode;
  TextInputType keyboardType;
  bool isError;
  double width;
  String value;
  Function validator;
  String formControlName;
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
    Key key,
  }) : super(key: key);

  @override
  _ShadowedDropDownFieldState createState() => _ShadowedDropDownFieldState();
}

class _ShadowedDropDownFieldState extends State<ShadowedDropDownField> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: 50,
          width: widget.width,
          decoration: BoxDecoration(
            color: Colors.pink,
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
          child: FormBuilderDropdown(
            name: widget.formControlName,
            // itemHeight: 200,
            initialValue: widget.value,
            //keyboardAppearance: Brightness.dark,
            focusNode: widget.focusNode,
            style: TextFieldTextStyle,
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
              focusedErrorBorder: TextFieldInputBorder(),
              errorBorder: TextFieldInputBorder(),
            ),
            onChanged: widget.onChange,
            items: widget.list,
            validator: widget.validator,
          ),
        ),
      ],
    );
  }
}

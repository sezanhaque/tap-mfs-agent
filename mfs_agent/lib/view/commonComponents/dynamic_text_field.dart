import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Custom Text Field for Dynamic Text Field.
///
/// It will generate text field on runtime.
///
/// While taking decision from api response that
/// what will be the text field then we are using
/// this Text Field.
class DynamicTextField extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final String formControlName;
  final FocusNode focusNode;
  final String hintText;
  final TextEditingController ctrl;
  final TextInputType keyboardType;
  final List<TextInputFormatter> inputFormatters;
  final ValueChanged<String> onChange;
  final FormFieldValidator<String> validator;

  DynamicTextField({
    @required this.formKey,
    @required this.formControlName,
    this.focusNode,
    @required this.hintText,
    @required this.ctrl,
    @required this.keyboardType,
    @required this.inputFormatters,
    this.onChange,
    this.validator,
  });

  @override
  _DynamicTextFieldState createState() => _DynamicTextFieldState();
}

class _DynamicTextFieldState extends State<DynamicTextField> {
  // FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    // _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // final FocusNode focusNode = Focus.of(context);
    return TextFormField(
      controller: widget.ctrl,
      focusNode: widget.focusNode,
      keyboardType: widget.keyboardType,
      inputFormatters: widget.inputFormatters,
      onChanged: widget.onChange,
      validator: widget.validator,
      cursorColor: Colors.black,
      style: TextFieldTextStyle,
      decoration: InputDecoration(
        hintText: widget.hintText,
        filled: true,
        fillColor: Colors.white,
        border: TextFieldInputBorder(),
        contentPadding: EdgeInsets.symmetric(
            vertical: DropdownVerticalPadding,
            horizontal: TextfieldHorizontalPadding),
        enabledBorder: TextFieldInputBorder(),
        focusedBorder: TextFieldInputBorder(),
        focusedErrorBorder: TextFieldInputBorder(color: ErrorColor),
        errorBorder: TextFieldInputBorder(color: ErrorColor),

        // From ChatGPT
        // border: OutlineInputBorder(
        //   borderRadius: BorderRadius.circular(10),
        //   borderSide: BorderSide.none,
        // ),
        // enabledBorder: OutlineInputBorder(
        //   borderRadius: BorderRadius.circular(10.0),
        //   borderSide: BorderSide(
        //     color: Colors.grey.shade300,
        //   ),
        // ),
        // focusedBorder: OutlineInputBorder(
        //   borderRadius: BorderRadius.circular(10.0),
        //   borderSide: BorderSide(
        //     color: Colors.grey.shade400,
        //   ),
        // ),
        // contentPadding: EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
      ),
      // onTap: () {
      //   if (!_focusNode.hasFocus) {
      //     _focusNode.requestFocus();
      //   }
      // },
    );
  }
}

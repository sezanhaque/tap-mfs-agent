import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:flutter/material.dart';

class ShadowedCounterField extends StatefulWidget {
  final String? titleText;
  final Function? onChange;
  int? value;
  final int? maxValue;
  final int? minValue;

  ShadowedCounterField({
    this.titleText,
    this.onChange,
    this.value,
    this.maxValue,
    this.minValue,
    super.key,
  }) {
    if (value != null) {
      if (minValue != null && value! < minValue!) {
        value = minValue;
      }
    } else {
      if (minValue != null) {
        value = minValue;
      } else {
        value = 0;
      }
    }
  }
  @override
  ShadowedCounterFieldState createState() => ShadowedCounterFieldState();
}

class ShadowedCounterFieldState extends State<ShadowedCounterField> {
  void onCountUpdate(bool isAdd) {
    if (isAdd) {
      if (widget.maxValue != null && widget.value! + 1 <= widget.maxValue!) {
        widget.value = widget.value! + 1;
      } else if (widget.maxValue == null) {
        widget.value = widget.value! + 1;
      }
    } else if (!isAdd) {
      if (widget.minValue != null && widget.value! - 1 >= widget.minValue!) {
        widget.value = widget.value! - 1;
      } else if (widget.minValue == null) {
        widget.value = widget.value! - 1;
      }
    }
    if (widget.onChange != null) widget.onChange!(widget.value);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        inputShadowBox(
          color: Colors.white,
          child: Container(
            padding: EdgeInsets.symmetric(
              vertical: 0,
              horizontal: TextfieldHorizontalPadding,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(TextFieldBorderRadius),
              border: Border.all(color: TextFieldBorderColor),
            ),
            alignment: Alignment(1, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    widget.titleText!,
                    style: TextStyle(color: SubTextColor),
                  ),
                ),
                GestureDetector(
                  onTap: () => onCountUpdate(false),
                  child: Icon(Icons.remove_circle, color: PrimaryColor),
                ),
                Container(
                  alignment: Alignment(0, 0),
                  width: 30,
                  child: Text((widget.value.toString())),
                ),
                GestureDetector(
                  onTap: () => onCountUpdate(true),
                  child: Icon(Icons.add_circle, color: PrimaryColor),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

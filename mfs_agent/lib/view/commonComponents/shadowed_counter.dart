import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:flutter/material.dart';

class ShadowedCounterField extends StatefulWidget {
  String? titleText;
  Function? onChange;
  int? value;
  int? maxValue;
  int? minValue;

  ShadowedCounterField({
    this.titleText,
    this.onChange,
    this.value,
    this.maxValue,
    this.minValue,
    Key? key,
  }) : super(key: key) {
    if (this.value != null) {
      if (this.minValue != null && this.value! < this.minValue!) {
        this.value = this.minValue;
      }
    } else {
      if (this.minValue != null) {
        this.value = this.minValue;
      } else {
        this.value = 0;
      }
    }
  }
  @override
  _ShadowedCounterFieldState createState() => _ShadowedCounterFieldState();
}

class _ShadowedCounterFieldState extends State<ShadowedCounterField> {
  onCountUpdate(bool isAdd) {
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
                  vertical: 0, horizontal: TextfieldHorizontalPadding),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(TextFieldBorderRadious),
                  border: Border.all(color: TextFieldBorderColor)),
              alignment: Alignment(1, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Expanded(
                      child: Text(
                    widget.titleText!,
                    style: TextStyle(color: SubTextColor),
                  )),
                  GestureDetector(
                      onTap: () => onCountUpdate(false),
                      child: Icon(Icons.remove_circle, color: PrimaryColor)),
                  Container(
                      alignment: Alignment(0, 0),
                      width: 30,
                      child: Text((widget.value.toString()))),
                  GestureDetector(
                      onTap: () => onCountUpdate(true),
                      child: Icon(Icons.add_circle, color: PrimaryColor)),
                ],
              ),
            )),
      ],
    );
  }
}

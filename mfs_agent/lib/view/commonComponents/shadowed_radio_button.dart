import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/view/clonedWidgets/custom_radio_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ShadowedRadioButton extends StatefulWidget {
  final String leadingImagePath;
  final ValueChanged<dynamic>? onChange;
  final String? text;
  final dynamic value;
  final dynamic groupValue;
  final double? width;

  const ShadowedRadioButton({
    super.key,
    this.leadingImagePath = '',
    this.onChange,
    this.text,
    required this.value,
    required this.groupValue,
    this.width,
  });

  @override
  ShadowedRadioButtonState createState() => ShadowedRadioButtonState();
}

class ShadowedRadioButtonState extends State<ShadowedRadioButton> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => widget.onChange!(widget.value),
      child: Container(
        padding: EdgeInsets.all(15),
        // height: 48,
        width: widget.width,
        decoration: BoxDecoration(
          color: widget.value == widget.groupValue ? Green100 : Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(TextFieldBorderRadius),
            bottom: Radius.circular(TextFieldBorderRadius),
          ),
          boxShadow: [
            BoxShadow(
              color: TextFieldBorderColor.withValues(alpha: .5),
              blurRadius: 1,
              offset: const Offset(2, 2),
            ),
          ],
        ),
        child: Row(
          // mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            widget.leadingImagePath != ''
                ? SvgPicture.asset(widget.leadingImagePath)
                : SizedBox.shrink(),
            widget.leadingImagePath != ''
                ? SpaceHorizontalMedium()
                : SizedBox.shrink(),
            Expanded(
              child: Container(
                child: widget.text != null
                    ? Text(widget.text!)
                    : SizedBox.shrink(),
              ),
            ),
            SpaceHorizontalMedium(),
            Container(
              alignment: Alignment.centerRight,
              child: AppRadio(
                value: widget.value,
                groupValue: widget.groupValue,
                onChanged: (dynamic value) {
                  widget.onChange!(value);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

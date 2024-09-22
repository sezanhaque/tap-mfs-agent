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

  const ShadowedRadioButton(
      {Key? key,
      this.leadingImagePath = '',
      this.onChange,
      this.text,
      required this.value,
      required this.groupValue,
      this.width})
      : super(key: key);

  @override
  _ShadowedRadioButtonState createState() => _ShadowedRadioButtonState();
}

class _ShadowedRadioButtonState extends State<ShadowedRadioButton> {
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
              child:
                  widget.text != null ? Text(widget.text!) : SizedBox.shrink(),
            )),
            SpaceHorizontalMedium(),
            Container(
              alignment: Alignment.centerRight,
              child: Container(
                // width: 15,
                child: AppRadio(
                  value: widget.value,
                  groupValue: widget.groupValue,
                  onChanged: (dynamic value) {
                    widget.onChange!(value);
                  },
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

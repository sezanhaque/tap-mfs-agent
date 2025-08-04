import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

import '../../helper/colors_utils.dart';
import '../../helper/ui_utils.dart';
import '../../util/dimensions.dart';
import 'shadowed_text_field.dart';

class SearchBarWidget extends StatelessWidget {
  final String headerText;
  final TextEditingController textEditingController;
  final String hintText;
  final Function(String?) onChange;

  const SearchBarWidget({
    Key? key,
    required this.headerText,
    required this.textEditingController,
    required this.hintText,
    required this.onChange,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          alignment: Alignment(-1, 0),
          child: Text(
            headerText,
            textAlign: TextAlign.start,
            style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                color: COLOR_INPUT_TEXT),
          ),
        ),
        SpaceVerticalVerySmall(),
        FormBuilder(
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ShadowedTextField(
            ctrl: textEditingController,
            keyboardType: TextInputType.text,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^[a-zA-Z ]+$')),
            ],
            autofocus: false,
            hintText: hintText,
            onChange: onChange,
          ),
        ),
        SpaceVerticalSmall(),
        Container(
          height: .2,
          color: SubTextColor,
        ),
        SpaceVerticalVerySmall(),
      ],
    );
  }
}

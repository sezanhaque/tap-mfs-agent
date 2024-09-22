import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

Widget HeaderUnderlined({required title, textColor = SubTextColor}) => Column(
      children: [
        Container(
          alignment: Alignment(-1, 0),
          child: Text(
            title,
            textAlign: TextAlign.start,
            style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE, color: textColor),
          ),
        ),
        SpaceVerticalSmall(),
        Container(
          height: .2,
          color: SubTextColor,
        ),
      ],
    );

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:get/get.dart';

class SideMenuItem extends StatelessWidget {
  final String icon;
  final String text;

  SideMenuItem(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 20,
      margin: EdgeInsets.symmetric().copyWith(
        bottom: 20,
      ),
      child: Row(
        children: <Widget>[
          SvgPicture.asset(icon),
          SizedBox(width: 10),
          Text(
            this.text.tr,
            style: listTitleStyle.copyWith(
                fontWeight: FontWeight.w400, fontFamily: "Poppins"),
          ),
        ],
      ),
    );
  }

  final listTitleStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );
}

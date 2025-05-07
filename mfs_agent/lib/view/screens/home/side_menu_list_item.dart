import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:get/get.dart';

class SideMenuItem extends StatelessWidget {
  final String? icon;
  final String? text;
  final Function? onTap;

  SideMenuItem({
    this.icon,
    this.text,
    this.onTap = null,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      child: Container(
        decoration: BoxDecoration(),
        margin: EdgeInsets.symmetric().copyWith(
          bottom: 20,
        ),
        child: Row(
          children: <Widget>[
            SvgPicture.asset(icon!),
            SizedBox(width: 10),
            Text(
              this.text!.tr,
              style: listTitleStyle.copyWith(
                  fontWeight: FontWeight.w400, fontFamily: "Poppins"),
            ),
          ],
        ),
      ),
      onTap: onTap as void Function()?,
    );
  }

  final listTitleStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );
}

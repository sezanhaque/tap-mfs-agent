import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mfs_agent/view/screens/commonComponents/title_text.dart';

class CardUnit extends StatelessWidget {
  final String text;
  final Color color;
  final String img_path;
  final double cardHeight;
  final double cardWidth;
  const CardUnit(
      {Key key,
      this.color,
      this.img_path,
      this.text,
      this.cardHeight = null,
      this.cardWidth = null})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      width: 60,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: 50,
            width: 50,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              image: DecorationImage(
                  image: AssetImage(img_path), fit: BoxFit.scaleDown),
            ),
          ),
          SizedBox(
            height: 15,
          ),
          TitleText(
            text: text,
            fontHeight: 1,
            fontSize: 14,
          ),
        ],
      ),
    );
  }
}

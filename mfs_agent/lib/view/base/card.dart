import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/view/screens/commonComponents/title_text.dart';

class GridCardUnit extends StatelessWidget {
  final Color color;
  final String cardBodyImgPath;
  final String cardBodyText;
  final String cardFooterText;
  final double cardHeight;
  final double cardWidth;
  const GridCardUnit(
      {Key key,
      this.color,
      this.cardHeight,
      this.cardWidth,
      this.cardFooterText,
      this.cardBodyImgPath,
      this.cardBodyText})
      : super(key: key);
  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Container(
      width: cardWidth ?? (SizeConfig.screenWidth - 90) / 2,
      child: cardFooterText != null
          ? Column(
              children: [
                CardBody(
                  text: cardBodyText,
                  imgPath: cardBodyImgPath,
                  cardHeight: cardHeight,
                  cardWidth: cardWidth,
                  color: color,
                ),
                SpaceVerticalSmall(),
                TitleText(
                  textAlign: TextAlign.center,
                  text: cardFooterText,
                  fontHeight: 1,
                  fontSize: 10,
                ),
              ],
            )
          : CardBody(
              text: cardBodyText,
              imgPath: cardBodyImgPath,
              cardHeight: cardHeight,
              cardWidth: cardWidth,
              color: color,
            ),
    );
  }
}

class CardBody extends StatelessWidget {
  final String text;
  final String imgPath;
  final double cardHeight;
  final double cardWidth;
  final Color color;

  const CardBody(
      {Key key,
      this.cardHeight,
      this.cardWidth,
      this.color,
      this.text,
      this.imgPath})
      : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Container(
      height: cardHeight ?? cardWidth != null
          ? cardWidth / 1.2
          : (SizeConfig.screenWidth - 90) / 2.4,
      // width: cardWidth ?? (SizeConfig.screenWidth - 90) / 2,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadiousMedium,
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
                  image: AssetImage(imgPath), fit: BoxFit.scaleDown),
            ),
          ),
          text != null
              ? Column(
                  children: [
                    SizedBox(
                      height: 15,
                    ),
                    TitleText(
                      text: text,
                      fontHeight: 1,
                      fontSize: 14,
                    ),
                  ],
                )
              : Container()
        ],
      ),
    );
  }
}

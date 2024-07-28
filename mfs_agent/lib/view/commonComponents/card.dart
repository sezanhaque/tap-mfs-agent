import 'dart:ui';

import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/title_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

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

class CardWrap extends StatelessWidget {
  final double cardHeight;
  final double cardWidth;
  final Color color;
  final BoxConstraints boxConstraints;
  final Widget child;
  const CardWrap(
      {Key key,
      this.cardHeight,
      this.cardWidth,
      this.color,
      this.child,
      this.boxConstraints})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Container(
        height: cardHeight,
        width: cardWidth,
        // cardHeight ?? cardWidth != null
        //     ? cardWidth / 1.2
        //     : (SizeConfig.screenWidth - 90) / 2.4,

        // width: cardWidth ?? (SizeConfig.screenWidth - 90) / 2,
        constraints: boxConstraints,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadiusMedium,
        ),
        child: Container(alignment: Alignment(-1, 0), child: child));
  }
}

enum ImgType { Default, SVG, Network }

class CardBody extends StatelessWidget {
  final String text;
  final String imgPath;
  final double cardHeight;
  final double cardWidth;
  final Color color;
  int imageType = 0;
  bool isNetWorkImage = false;
  CardBody(
      {Key key,
      this.cardHeight,
      this.cardWidth,
      this.color,
      this.text,
      this.imgPath})
      : super(key: key) {
    List<String> fractions = this.imgPath.split('.');
    if (fractions[fractions.length - 1] == ('svg') ||
        fractions[fractions.length - 1] == ('SVG')) {
      this.imageType = ImgType.SVG.index;
    } else if (Uri.parse(this.imgPath).isAbsolute) {
      this.imageType = ImgType.Network.index;
    } else {
      this.imageType = ImgType.Default.index;
    }
  }

  nonDefaultImageWidget() {
    if (this.imageType == ImgType.SVG.index) {
      return SvgPicture.asset(
        imgPath,
        fit: BoxFit.contain,
        // height: 30,
        // width: 30,
      );
    } else if (this.imageType == ImgType.Network.index) {
      return Image.network(
        imgPath,
        fit: BoxFit.contain,
        errorBuilder:
            (BuildContext context, Object exception, StackTrace stackTrace) {
          return Text(
            'Logo',
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
          );
        },
        // height: 30,
        // width: 30,
      );
    } else
      return SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return CardWrap(
      cardHeight: cardHeight,
      cardWidth: cardWidth,
      color: color,
      child: Center(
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
              ),
              child: Center(
                  child: this.imageType != ImgType.Default.index
                      ? (this.imageType == ImgType.Network.index
                          ? Container(
                              child: ClipOval(
                              child: SizedBox.fromSize(
                                size: Size.fromRadius(50),
                                child:
                                    // FadeInImage.assetNetwork(
                                    //     fit: BoxFit.contain,
                                    //     placeholder: 'assets/image/tap_logo.jpeg',
                                    //     image: imgPath)
                                    Image.network(
                                  imgPath,
                                  fit: BoxFit.contain,
                                  loadingBuilder:
                                      (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Center(
                                        child: CircularProgressIndicator());
                                  },
                                  errorBuilder: (BuildContext context,
                                      Object exception, StackTrace stackTrace) {
                                    return Image.asset(ImageConstants.TAP_LOGO,
                                        fit: BoxFit.contain);
                                  },
                                ),
                              ),
                            ))
                          : Container(
                              child: SvgPicture.asset(
                                imgPath,
                                fit: BoxFit.contain,
                                height: 25,
                                width: 25,
                              ),
                            ))
                      : Container(
                          height: 25,
                          width: 25,
                          decoration: BoxDecoration(
                              image: DecorationImage(
                                  image: AssetImage(imgPath),
                                  fit: BoxFit.contain)),
                        )),
              // Center(
              //   child: Container(
              //       height: 30,
              //       width: 30,
              //       decoration: BoxDecoration(
              //         // shape: BoxShape.circle,
              //         image: this.imageType != ImgType.Default.index
              //             ? null
              //             : DecorationImage(
              //                 image: AssetImage(imgPath),
              //                 fit: BoxFit.contain),
              //       ),
              //       child: Center(child: nonDefaultImageWidget())),
              // ),
            ),
            text != null
                ? Column(
                    children: [
                      SpaceVerticalSmall(),
                      Text(
                        text,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                            fontSize: Dimensions.FONT_SIZE_SMALL,
                            fontWeight: FontWeight.w500),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  )
                : Container()
          ],
        ),
      ),
    );
  }
}

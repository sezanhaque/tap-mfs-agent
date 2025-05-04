import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/title_text.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class GridCardUnit extends StatelessWidget {
  final Color? color;
  final String? cardBodyImgPath;
  final String? cardBodyText;
  final String? cardFooterText;
  final double? cardHeight;
  final double? cardWidth;

  const GridCardUnit({
    Key? key,
    this.color,
    this.cardHeight,
    this.cardWidth,
    this.cardFooterText,
    this.cardBodyImgPath,
    this.cardBodyText,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: cardWidth ?? (SizeConfig.screenWidth! - 90) / 2,
      child: Column(
        children: [
          CardBody(
            text: cardBodyText,
            imgPath: cardBodyImgPath,
            cardHeight: cardHeight,
            cardWidth: cardWidth,
            color: color,
          ),
          if (cardFooterText != null) ...[
            SpaceVerticalSmall(),
            TitleText(
              textAlign: TextAlign.center,
              text: cardFooterText!,
              fontHeight: 1,
              fontSize: 10,
            ),
          ],
        ],
      ),
    );
  }
}

class CardWrap extends StatelessWidget {
  final double? cardHeight;
  final double? cardWidth;
  final Color? color;
  final BoxConstraints? boxConstraints;
  final Widget? child;

  const CardWrap({
    Key? key,
    this.cardHeight,
    this.cardWidth,
    this.color,
    this.child,
    this.boxConstraints,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: cardHeight,
      width: cardWidth,
      constraints: boxConstraints,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadiusMedium,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: child,
      ),
    );
  }
}

enum ImgType { asset, svg, network, none }

class CardBody extends StatelessWidget {
  final String? text;
  final String? imgPath;
  final double? cardHeight;
  final double? cardWidth;
  final Color? color;

  const CardBody({
    Key? key,
    this.text,
    this.imgPath,
    this.cardHeight,
    this.cardWidth,
    this.color,
  }) : super(key: key);

  ImgType _getImageType(String? path) {
    if (path == null) return ImgType.none;
    if (path.endsWith('.svg')) return ImgType.svg;
    if (Uri.tryParse(path)?.isAbsolute ?? false) return ImgType.network;
    return ImgType.asset;
  }

  Widget _buildImage(String? path) {
    final type = _getImageType(path);

    switch (type) {
      case ImgType.svg:
        return SvgPicture.asset(path!, fit: BoxFit.contain);
      case ImgType.network:
        return ClipOval(
          child: SizedBox.fromSize(
            size: const Size.fromRadius(50), // Image radius
            child: CachedNetworkImage(
              imageUrl: path!,
              fit: BoxFit.contain,
              errorWidget: (context, url, error) => const Icon(Icons.error),
              placeholder: (context, url) => const SizedBox(
                height: 50,
                width: 50,
                child: CircularProgressIndicator(),
              ),
            ),
          ),
        );
      case ImgType.asset:
        return Image.asset(path!, fit: BoxFit.contain);
      default:
        return const SizedBox.shrink();
    }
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
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Center(child: _buildImage(imgPath)),
            ),
            if (text != null) ...[
              const SizedBox(height: 6),
              Text(
                text!,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_SMALL,
                    fontWeight: FontWeight.w500),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

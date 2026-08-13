import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../util/dimensions.dart';
import '../../util/image_constants.dart';

/// Bank logo with a bounded decode size.
///
/// Bank logos are served at full resolution but never rendered larger than a
/// list-tile leading slot, so decoding them at their natural size wasted a
/// large amount of image cache memory. [memCacheWidth]/[memCacheHeight] cap the
/// decode at the physical pixels actually painted.
class BankLogo extends StatelessWidget {
  const BankLogo({
    super.key,
    required this.logoUrl,
    this.width = Dimensions.LOGO_WIDTH,
    this.height = Dimensions.LOGO_HEIGHT,
  });

  final String logoUrl;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final double dpr = MediaQuery.devicePixelRatioOf(context);

    return SizedBox(
      width: width,
      height: height,
      child: CachedNetworkImage(
        imageUrl: logoUrl,
        width: width,
        height: height,
        fit: BoxFit.contain,
        memCacheWidth: (width * dpr).round(),
        memCacheHeight: (height * dpr).round(),
        placeholder: (context, url) => const Center(
          child: SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
        errorWidget: (context, url, error) =>
            Image.asset(ImageConstants.TAP_LOGO, fit: BoxFit.contain),
      ),
    );
  }
}

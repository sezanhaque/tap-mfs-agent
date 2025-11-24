import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

import '../../helper/colors_utils.dart';
import '../../helper/ui_utils.dart';
import '../../util/dimensions.dart';
import '../../util/image_constants.dart';

/// A widget that displays a service title bar with an underline and a logo.
///
/// This widget is used to show the title of a service along with its logo.
///
/// It consists of a row containing a logo image and a title text.
///
/// The [title] text is displayed using a Text widget with a large font size.
///
/// The [logo] is displayed using a CachedNetworkImage to handle image loading and caching.
///
/// @author [Sayedul Haque Sarker] [sezansarker@gmail.com]
Widget serviceTitleBarUnderline({required String title, required String logo}) {
  return Column(
    children: [
      Row(
        children: [
          CachedNetworkImage(
            imageUrl: logo,
            width: Dimensions.LOGO_WIDTH,
            height: Dimensions.LOGO_HEIGHT,
            fit: BoxFit.contain,
            placeholder: (context, url) => CircularProgressIndicator(),
            errorWidget: (context, url, error) =>
                Image.asset(ImageConstants.TAP_LOGO, fit: BoxFit.contain),
          ),
          SpaceHorizontalMedium(),
          Expanded(
            child: Text(
              title,
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE),
              maxLines: 1,
              textAlign: TextAlign.start,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      SpaceVerticalSmall(),
      horizontalLine(),
    ],
  );
}

/// A widget that displays a header with a title and an image of a service.
///
/// The [title] is displayed as a text widget with a large font size.
///
/// The [imageUrl] is used to load an image using CachedNetworkImage.
///
/// The [titleName] is a string that can be customized to change the prefix of the title.
///
/// @author [Sayedul Haque Sarker] [sezansarker@gmail.com]
Widget serviceHeaderInfo(
    {required String title,
    required String imageUrl,
    String titleName = "to"}) {
  return Row(
    children: [
      Text(
        '${titleName.tr}D: ',
        style: TextStyle(
            fontSize: Dimensions.FONT_SIZE_DEFAULT, color: SubTextColor),
      ),
      SpaceHorizontalMedium(),
      Expanded(child: Text(title, style: TextStyle(color: SubTextColor))),
      CachedNetworkImage(
        imageUrl: imageUrl,
        width: Dimensions.LOGO_WIDTH,
        height: Dimensions.LOGO_HEIGHT,
        fit: BoxFit.contain,
        placeholder: (context, url) => CircularProgressIndicator(),
        errorWidget: (context, url, error) =>
            Image.asset(ImageConstants.TAP_LOGO, fit: BoxFit.contain),
      )
    ],
  );
}

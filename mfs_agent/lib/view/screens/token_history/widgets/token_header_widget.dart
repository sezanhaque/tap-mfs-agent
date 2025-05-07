import 'package:agentapp/controller/token_history_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class TokenHeaderWidget extends StatelessWidget {
  const TokenHeaderWidget({
    super.key,
    required TokenHistoryController controller,
  }) : _controller = controller;

  final TokenHistoryController _controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            CachedNetworkImage(
              imageUrl: _controller.selectedTokenItem.iconSource!,
              height: Dimensions.LOGO_HEIGHT,
              width: Dimensions.LOGO_WIDTH,
              fit: BoxFit.contain,
              placeholder: (context, url) => CircularProgressIndicator(),
              errorWidget: (context, url, error) =>
                  Image.asset(ImageConstants.TAP_LOGO, fit: BoxFit.contain),
            ),
            SpaceHorizontalMedium(),
            Expanded(
              child: Text(
                _controller.selectedTokenItem.description!,
                style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                  color: COLOR_INPUT_TEXT,
                ),
              ),
            ),
          ],
        ),
        SpaceVerticalSmall(),
        horizontalLine(),
      ],
    );
  }
}

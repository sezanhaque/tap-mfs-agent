import 'package:agentapp/helper/ui_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SvgIcon extends StatelessWidget {
  final String iconpath;
  final double height;
  final double width;
  final Color color;
  final Function? onPress;

  const SvgIcon({
    super.key,
    required this.iconpath,
    this.height = SvgIconHeight,
    this.width = SvgIconWidth,
    this.color = Colors.white,
    this.onPress,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPress as void Function()?,
      child: SvgPicture.asset(
        iconpath,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        height: height,
        width: width,
        allowDrawingOutsideViewBox: true,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mfs_agent/helper/ui_utils.dart';

class SvgIcon extends StatelessWidget {
  final String iconpath;
  final double height;
  final double width;
  final Color color;
  final Function onPress;

  const SvgIcon({
    Key key,
    @required this.iconpath,
    this.height=SvgIconHeight,
    this.width=SvgIconWidth,
    this.color=Colors.white,
    this.onPress=null,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPress,
      child: SvgPicture.asset(
          iconpath,
          color: color,
          height: height,
          width: width,
          allowDrawingOutsideViewBox: true,
      ),
    );
  }
}
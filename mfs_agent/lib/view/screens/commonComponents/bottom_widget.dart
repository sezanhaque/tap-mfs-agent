import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';

class BottomWidget extends StatelessWidget {
  final double leftPadding;
  final double rightPadding;
  final double topPadding;
  final double bottomPadding;
  final MainAxisAlignment mainAxisAlignment;
  final MainAxisSize mainAxisSize;
  final List<Widget> children;

  const BottomWidget(
      {Key key,
      this.leftPadding = AppLeftPadding,
      this.rightPadding = AppRightPadding,
      this.topPadding = 0,
      this.bottomPadding = AppBottomPadding,
      this.mainAxisAlignment = MainAxisAlignment.start,
      this.mainAxisSize = MainAxisSize.min,
      this.children = const <Widget>[]})
      : super(key: key);
  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Padding(
        padding: EdgeInsets.only(
            top: topPadding,
            left: leftPadding,
            right: rightPadding,
            bottom: getProportionateScreenHeight(25)),
        child: Column(
          mainAxisAlignment: mainAxisAlignment,
          mainAxisSize: mainAxisSize,
          children: [...children],
        ));
  }
}

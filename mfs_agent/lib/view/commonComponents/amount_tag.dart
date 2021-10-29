import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/dimensions.dart';

class AmountTag extends StatelessWidget {
  final double amount;

  const AmountTag({Key key, @required this.amount}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Container(
      height: 30,
      width: 64,
      padding: EdgeInsets.symmetric(vertical: 7, horizontal: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadiusExtraSmall,
        boxShadow: [ShadowMedium],
      ),
      child: Center(
        child: Container(
          height: 14,
          alignment: Alignment(0, 0),
          child: Text(
            "৳ ${amount.toInt()}",
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

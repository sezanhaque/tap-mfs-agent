import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:flutter/material.dart';

class AmountTag extends StatelessWidget {
  final int amount;

  const AmountTag({super.key, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      width: 70,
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

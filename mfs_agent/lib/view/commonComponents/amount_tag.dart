import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:flutter/material.dart';

class AmountTag extends StatelessWidget {
  final int amount;

  const AmountTag({super.key, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadiusExtraSmall,
      shadowColor: ShadowMedium.color,
      elevation: ShadowMedium.blurRadius,
      child: Ink(
        height: 30,
        width: 75,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(borderRadius: BorderRadiusExtraSmall),
        child: Center(
          child: Text(
            "৳ $amount",
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

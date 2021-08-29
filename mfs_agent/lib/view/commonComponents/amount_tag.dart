import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/ui_utils.dart';

class AmountTag extends StatelessWidget {
  final double amount;

  const AmountTag({Key key, @required this.amount}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Container(
      height: 30,
      padding: EdgeInsets.symmetric(vertical: 7, horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadiusExtraSmall,
        boxShadow: [ShadowMedium],
      ),
      child: Text("৳ $amount"),
    );
  }
}

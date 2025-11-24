import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/view/commonComponents/title_text.dart';
import 'package:flutter/material.dart';

class IconText extends StatelessWidget {
  final String? image;
  final String? message;

  const IconText({super.key, this.message, this.image});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Padding(
          padding: EdgeInsets.only(right: 8),
          child: Center(
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                image: DecorationImage(image: AssetImage(image!)),
              ),
              height: getProportionateScreenHeight(35),
              width: getProportionateScreenHeight(35),
            ),
          ),
        ),
        TitleText(text: message, fontSize: 18, fontHeight: 1),
      ],
    );
  }
}

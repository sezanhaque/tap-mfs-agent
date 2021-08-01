import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/view/screens/commonComponents/title_text.dart';

class IconText extends StatelessWidget {
  String image;
  String message;
  Color color = Color(0xFF006E2D);

  IconText({
    Key key,
    this.message,
    this.image,
  }) : super(key: key);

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
                  image: DecorationImage(
                    image: AssetImage(image),
                  )),
              height: getProportionateScreenHeight(35),
              width: getProportionateScreenHeight(35),
            ),
          ),
        ),
        TitleText(
          text: message,
          fontSize: 18,
          fontHeight: 1,
        ),
      ],
    );
  }
}

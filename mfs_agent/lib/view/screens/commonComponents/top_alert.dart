import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/view/screens/commonComponents/title_text.dart';

class TopAlert extends StatelessWidget {
  const TopAlert({
    Key key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: SizeConfig.screenHeight * .07,
      color: Color(0xFFFCA23C),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(left: 15, right: 5),
            child: Icon(
              Icons.access_time,
              size: 22,
              color: Colors.white,
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TitleText(
                text: 'Session Expired!',
                color: Colors.white,
                fontSize: 14,
              ),
              TitleText(
                text:
                    'Your session expired due to inactivity. Please log in again. Thanks!',
                color: Colors.white,
                fontSize: 12,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

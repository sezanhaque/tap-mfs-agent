import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/view/commonComponents/title_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TopAlert extends StatelessWidget {
  const TopAlert({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: SizeConfig.screenHeight! * .07,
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
                text: 'session_expired'.tr,
                color: Colors.white,
                fontSize: 14,
              ),
              TitleText(
                text: 'session_expired_due_to_inactivity'.tr,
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

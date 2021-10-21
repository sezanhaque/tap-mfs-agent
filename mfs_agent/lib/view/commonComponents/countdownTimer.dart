import 'dart:async';

import 'package:flutter/material.dart';
import "package:get/get_utils/src/extensions/internacionalization.dart";
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/dimensions.dart';

class CountdownTimer extends StatefulWidget {
  CountdownTimer({Key key, this.onComplete, this.startFrom}) : super(key: key);
  final Function onComplete;
  final int startFrom;

  @override
  _CountdownTimerState createState() => _CountdownTimerState();
}

class _CountdownTimerState extends State<CountdownTimer> {
  Timer _timer;
  int remainingSeconds = 0;

  @override
  void initState() {
    startTimer();
  }

  @override
  void dispose() {
    super.dispose();
    _timer.cancel();
  }

  void startTimer() {
    if (_timer != null) _timer.cancel();
    int start = widget.startFrom;
    remainingSeconds = start;
    const oneSec = const Duration(seconds: 1);
    _timer = new Timer.periodic(
      oneSec,
      (Timer timer) {
        setState(() {
          if (start > 0) {
            start--;
            remainingSeconds = start;
          } else {
            if (widget.onComplete != null) widget.onComplete();
            _timer.cancel();
          }
        });
      },
    );
  }

  String getRemainingTime() {
    int minutes = (remainingSeconds / 60).toInt();
    int seconds = remainingSeconds % 60;
    String minutesString = minutes.toString();
    String secondsString = seconds.toString();
    if (minutesString.length == 1) minutesString = '0' + minutesString;
    if (secondsString.length == 1) secondsString = '0' + secondsString;
    return minutesString + ':' + secondsString;
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Container(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                getRemainingTime(),
                style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_SMALL,
                ),
              ),
              SpaceHorizontalSmall(),
              Container(
                height: 12,
                width: 12,
                child: CircularProgressIndicator(
                  value: remainingSeconds / widget.startFrom,
                  strokeWidth: 2,
                  backgroundColor: RadiusColor,
                  valueColor: AlwaysStoppedAnimation(PrimaryColor),
                ),
              )
            ],
          ),
          SpaceVerticalLarge(),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'didnt_receive_otp'.tr,
                style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                ),
              ),
              GestureDetector(
                child: Text(
                  'resend_otp'.tr,
                  style: TextStyle(
                    color: PrimaryColor,
                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                  ),
                ),
                onTap: () {
                  startTimer();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

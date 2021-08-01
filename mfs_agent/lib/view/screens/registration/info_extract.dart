import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class InfoExtract extends StatelessWidget {
  const InfoExtract({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: Scaffold(
        body: Center(
            child: CircularPercentIndicator(
          //circular progress indicator
          radius: 300.0,
          //radius for circle
          lineWidth: 10.0,
          //width of circle line
          animation: true,
          //animate when it shows progress indicator first
          percent: 60 / 100,
          //vercentage value: 0.6 for 60% (60/100 = 0.6)
          center: Text(
            "প্লিজ অপেক্ষা করুন\n আপনার  জাতীয় পরিচয়পত্রের তথ্য এক্সট্র্যাক্ট করা হচ্ছে",
            style: TextStyle(fontSize: 18.0),
            textAlign: TextAlign.center,
          ),
          //center text, you can set Icon as well
          backgroundColor: Colors.grey.withOpacity(.3),
          //backround of progress bar
          circularStrokeCap: CircularStrokeCap.round,
          //corner shape of progress bar at start/end
          progressColor: PrimaryColor, //progress bar color
        )),
      ),
    );
  }
}

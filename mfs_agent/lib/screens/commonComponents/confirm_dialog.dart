import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/screens/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/screens/commonComponents/title_text.dart';

class ConfirmDialog extends StatelessWidget {
  final String title;
  final String header;
  final String positiveBtn;
  final String negativeBtn;
  final Function positivePressed;
  final Function negativePressed;

  const ConfirmDialog({
    this.header = '',
    this.title = '',
    this.positiveBtn = '',
    this.negativeBtn = '',
    this.negativePressed,
    this.positivePressed,
    Key key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      actionsPadding: EdgeInsets.zero,
      titlePadding: EdgeInsets.only(right: 10, top: 10),
      contentPadding: EdgeInsets.zero,
      title: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          CustomIconButton(
            icon: Icons.clear,
            alignment: Alignment.topRight,
            color: ErrorColor,
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CustomIconButton(
            icon: Icons.error_outline_outlined,
            alignment: Alignment.center,
            color: ErrorColor,
            size: 140,
          ),
          SizedBox(
            height: 30,
          ),
          TitleText(
            text:
                'এই নাম্বার ইতিমধ্যে একবার ব্যবহার হয়েছে। আপনাকে নতুন আরেকটি নাম্বার দিয়ে রেজিস্ট্রেশান করতে হবে।',
            textAlign: TextAlign.center,
            fontSize: 18,
            fontHeight: 1,
          ),
          SizedBox(
            height: 30,
          ),
          Container(
            height: 60,
            width: double.infinity,
            color: ErrorColor,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                TitleText(
                  text: 'পুনরায় চেষ্টা করুন',
                  fontSize: 20,
                  color: Colors.white,
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

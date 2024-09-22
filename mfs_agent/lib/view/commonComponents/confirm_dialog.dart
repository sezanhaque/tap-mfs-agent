import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/view/commonComponents/title_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'custom_icon_button.dart';

class ConfirmDialog extends StatelessWidget {
  final String title;
  final String header;
  final String positiveBtn;
  final String negativeBtn;
  final Function? positivePressed;
  final Function? negativePressed;
  final String text;

  const ConfirmDialog({
    this.header = '',
    this.title = '',
    this.positiveBtn = '',
    this.negativeBtn = '',
    this.negativePressed,
    this.positivePressed,
    this.text = '',
    Key? key,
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
            onPressed: () {
              Navigator.pop(context);
            },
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
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          SizedBox(
            height: 30,
          ),
          Container(
            padding: EdgeInsets.all(10.0),
            child: TitleText(
              text: text, //'number_already_used_message'.tr,
              textAlign: TextAlign.center,
              fontSize: 18,
              fontHeight: 1,
            ),
          ),
          SizedBox(
            height: 30,
          ),
          InkWell(
            onTap: () {
              Get.back();
            },
            child: Ink(
              height: 60,
              width: double.infinity,
              color: ErrorColor,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  TitleText(
                    text: 'please_try_again'.tr,
                    fontSize: 20,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

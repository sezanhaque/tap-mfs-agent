import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/screens/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/screens/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/screens/commonComponents/custom_raised_button.dart';
import 'package:mfs_agent/screens/commonComponents/digit_input.dart';
import 'package:mfs_agent/screens/commonComponents/footer_button.dart';
import 'package:mfs_agent/screens/commonComponents/shadowed_text_field.dart';
import 'package:mfs_agent/screens/commonComponents/title_text.dart';

class TechnicalError extends StatelessWidget {
  TechnicalError({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        bottomNavigationBar: BottomWidget(
          children: [
            Padding(
              padding: EdgeInsets.only(
                  bottom: SizeConfig.screenHeight * FooterTextPadding),
              child: FooterButton(
                title: 'জাতীয় পরিচয়পত্রের ছবি পুনরায় তুলুন',
                onPress: () {
                  //Navigator.pushNamed(context, '/operator-selection');
                },
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Container(
            child: Padding(
              padding: EdgeInsets.only(
                left: AppLeftPadding,
                right: AppRightPadding,
                top: 20,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CustomIconButton(
                        icon: Icons.arrow_back,
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 60,
                  ),
                  IconButton(
                    //splashRadius: 50,
                    iconSize: 350,
                    padding: EdgeInsets.zero,
                    alignment: Alignment.bottomCenter,
                    icon: Icon(
                      Icons.error_outline_rounded,
                      size: 350,
                    ),
                    color: ErrorColor,
                    disabledColor: ErrorColor,
                    // onPressed: () {
                    //   //Navigator.pop(context);
                    // },
                  ),
                  // CustomIconButton(
                  //   icon: Icons.error_outline_outlined,
                  //   alignment: Alignment.bottomCenter,
                  //   color: ErrorColor,
                  //   size: 400,
                  // ),
                  SizedBox(
                    height: 40,
                  ),
                  TitleText(
                    text:
                        'টেকনিকাল সমস্যার কারনে আপনার জাতীয় পরিচয়পত্রের তথ্য সফলভাবে এক্সট্র্যাক্ট করা সম্ভব হয়নি। ',
                    fontSize: 18,
                    textAlign: TextAlign.center,
                    //fontWeight: FontWeight.bold,
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

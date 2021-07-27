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
import 'package:mfs_agent/screens/commonComponents/image_upload.dart';
import 'package:mfs_agent/screens/commonComponents/shadowed_dropdown_field.dart';
import 'package:mfs_agent/screens/commonComponents/shadowed_text_field.dart';
import 'package:mfs_agent/screens/commonComponents/title_text.dart';

class TinCertificate extends StatelessWidget {
  TinCertificate({Key key}) : super(key: key);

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
              child: Column(
                children: [
                  FooterButton(
                    title: 'পরবর্তী ধাপ',
                    onPress: () {
                      //Navigator.pushNamed(context, '/take-selfie');
                    },
                  ),
                ],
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
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CustomIconButton(
                        icon: Icons.arrow_back,
                      ),
                      TitleText(
                        textAlign: TextAlign.right,
                        text: 'Step 3/5',
                      )
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    'TIN সার্টিফিকেট',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w300,
                      //color: SubTextColor,
                    ),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  ImageUpload(
                    btnText: 'গ্যালারী থেকে সিলেক্ট করুন',
                    bgColor: BtnDisableColor,
                    icon: Icons.image,
                  ),
                  SizedBox(
                    height: 40,
                  ),
                  ImageUpload(
                    btnText: 'ছবি তুলুন',
                    bgColor: ImageBgColor,
                    icon: Icons.camera_alt,
                  ),
                  SizedBox(
                    height: 40,
                  ),
                  TitleText(
                    text:
                        'রেজিস্ট্রেশান সম্পন্ন করতে অনুগ্রহপূর্বক আপনার  আপডেটেড TIN সার্টিফিকেটের ছবি তুলুন অথবা গ্যালারী থেকে সিলেক্ট করুন',
                    fontSize: 16,
                    color: SubTextColor,
                    textAlign: TextAlign.center,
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

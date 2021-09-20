import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/commonComponents/image_upload.dart';
import 'package:mfs_agent/view/commonComponents/title_text.dart';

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
                    title: 'next_step'.tr,
                    onPress: () {
                      //Navigator.pushNamed(context, '/take-selfie');
                      Get.toNamed(RouteHelper.getSelfieInstructionRoute());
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
                        onPressed: () {
                          Navigator.pop(context);
                        },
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
                    'tin_certificate'.tr,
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
                    btnText: 'select_from_gallery'.tr,
                    bgColor: BtnDisableColor,
                    icon: Icons.image,
                  ),
                  SizedBox(
                    height: 40,
                  ),
                  ImageUpload(
                    btnText: 'capture_photo'.tr,
                    bgColor: ImageBgColor,
                    icon: Icons.camera_alt,
                  ),
                  SizedBox(
                    height: 40,
                  ),
                  TitleText(
                    text: 'updated_tim_photo_upload'.tr,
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

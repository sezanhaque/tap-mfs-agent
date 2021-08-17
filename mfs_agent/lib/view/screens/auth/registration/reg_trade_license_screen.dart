import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mfs_agent/controller/registration_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/view/screens/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/screens/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/image_upload.dart';
import 'package:mfs_agent/view/screens/commonComponents/title_text.dart';

class RegTradeLicenseScreen extends StatelessWidget {
  RegTradeLicenseScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<RegistrationController>(
        builder: (regController) {
          return Scaffold(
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
                          //todo call the upload API here, after success route to
                          Get.toNamed(RouteHelper.getTinCertificateRoute());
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
                        'trade_licence'.tr,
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
                      Obx(
                        () => ImageUpload(
                          onClick: () async {
                            final ImagePicker _picker = ImagePicker();
                            // Pick an image
                            final XFile image = await _picker.pickImage(
                                source: ImageSource.gallery);
                            regController.tradeLicenseImageFile =
                                File(image.path);
                            regController.isTlSelectedFromGallery.value = true;
                            regController.isTlSelectedFromCamera.value = false;
                          },
                          btnText: regController.isTlSelectedFromGallery.value
                              ? 'done_successfully'.tr
                              : 'select_from_gallery'.tr,
                          bgColor: BtnDisableColor,
                          icon: Icons.image,
                        ),
                      ),
                      SizedBox(
                        height: 40,
                      ),
                      Obx(
                        () => ImageUpload(
                          onClick: () {
                            Get.toNamed(RouteHelper.getRegDocumentCameraRoute(AppConstants.REG_IMAGE_TYPE_TRADE_LICENSE));
                          },
                          btnText: regController.isTlSelectedFromCamera.value
                              ? 'done_successfully'.tr
                              : 'capture_photo'.tr,
                          bgColor: ImageBgColor,
                          icon: Icons.camera_alt,
                        ),
                      ),
                      SizedBox(
                        height: 40,
                      ),
                      TitleText(
                        text: 'trade_license_instruction'.tr,
                        fontSize: 16,
                        color: SubTextColor,
                        textAlign: TextAlign.center,
                      )
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

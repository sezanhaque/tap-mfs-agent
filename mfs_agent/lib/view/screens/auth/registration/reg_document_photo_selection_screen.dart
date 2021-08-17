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

class RegDocumentPhotoSelectionScreen extends StatelessWidget {
  RegDocumentPhotoSelectionScreen({Key key, @required this.imageType})
      : super(key: key);
  final String imageType;

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    String pageTitle;
    String pageFooter;

    if (AppConstants.REG_IMAGE_TYPE_TRADE_LICENSE == imageType) {
      pageTitle = 'trade_licence'.tr;
      pageFooter = 'trade_license_photo_instruction'.tr;
    } else if (AppConstants.REG_IMAGE_TYPE_TIN_CERT == imageType) {
      pageTitle = 'tin_cert'.tr;
      pageFooter = 'tin_cert_photo_instruction'.tr;
    } else {
      pageTitle = 'photo_of_shop'.tr;
      pageFooter = 'shop_photo_instruction'.tr;
    }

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
                          print("imageType = $imageType");
                          //todo call the upload API here, after success route to
                          if (AppConstants.REG_IMAGE_TYPE_TRADE_LICENSE ==
                              imageType) {
                            Get.toNamed(
                                RouteHelper.getRegDocumentPhotoSelectionRoute(
                                    AppConstants.REG_IMAGE_TYPE_TIN_CERT));
                          } else if (AppConstants.REG_IMAGE_TYPE_TIN_CERT ==
                              imageType) {
                            Get.toNamed(
                                RouteHelper.getRegDocumentPhotoSelectionRoute(
                                    AppConstants.REG_IMAGE_TYPE_SHOP));
                          } else {
                            //todo the registration process is done. Show the final screen
                          }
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
                        pageTitle,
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

                            if (AppConstants.REG_IMAGE_TYPE_TRADE_LICENSE ==
                                imageType) {
                              regController.tradeLicenseImageFile =
                                  File(image.path);
                              regController.isTlSelectedFromGallery.value =
                                  true;
                              regController.isTlSelectedFromCamera.value =
                                  false;
                            } else if (AppConstants.REG_IMAGE_TYPE_TIN_CERT ==
                                imageType) {
                              regController.tinImageFile = File(image.path);
                              regController.isTinSelectedFromGallery.value =
                                  true;
                              regController.isTinSelectedFromCamera.value =
                                  false;
                            } else {
                              regController.shopImageFile = File(image.path);
                              regController.isShopSelectedFromGallery.value =
                                  true;
                              regController.isShopSelectedFromCamera.value =
                                  false;
                            }
                          },
                          btnText: AppConstants.REG_IMAGE_TYPE_TRADE_LICENSE ==
                                  imageType
                              ? (regController.isTlSelectedFromGallery.value
                                  ? 'done_successfully'.tr
                                  : 'select_from_gallery'.tr)
                              : AppConstants.REG_IMAGE_TYPE_TIN_CERT ==
                                      imageType
                                  ? (regController
                                          .isTinSelectedFromGallery.value
                                      ? 'done_successfully'.tr
                                      : 'select_from_gallery'.tr)
                                  : (regController
                                          .isShopSelectedFromGallery.value
                                      ? 'done_successfully'.tr
                                      : 'select_from_gallery'.tr),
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
                            if (AppConstants.REG_IMAGE_TYPE_TRADE_LICENSE ==
                                    imageType ||
                                AppConstants.REG_IMAGE_TYPE_TIN_CERT ==
                                    imageType) {
                              Get.toNamed(RouteHelper.getRegDocumentCameraRoute(
                                  imageType));
                            } else {
                              Get.toNamed(RouteHelper.getRegShopCameraRoute());
                            }
                          },
                          btnText: AppConstants.REG_IMAGE_TYPE_TRADE_LICENSE ==
                                  imageType
                              ? (regController.isTlSelectedFromCamera.value
                                  ? 'done_successfully'.tr
                                  : 'capture_photo'.tr)
                              : AppConstants.REG_IMAGE_TYPE_TIN_CERT ==
                                      imageType
                                  ? (regController.isTinSelectedFromCamera.value
                                      ? 'done_successfully'.tr
                                      : 'capture_photo'.tr)
                                  : (regController
                                          .isShopSelectedFromCamera.value
                                      ? 'done_successfully'.tr
                                      : 'capture_photo'.tr),
                          bgColor: ImageBgColor,
                          icon: Icons.camera_alt,
                        ),
                      ),
                      SizedBox(
                        height: 40,
                      ),
                      TitleText(
                        text: pageFooter,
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

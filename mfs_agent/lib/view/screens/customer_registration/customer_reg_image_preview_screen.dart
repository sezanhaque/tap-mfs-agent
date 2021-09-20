import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/customer_onboarding_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/commonComponents/title_text.dart';

class CustomerRegImagePreviewScreen extends StatelessWidget {
  final String imageType;
  String pageTitle;
  String imagePath;

  CustomerRegImagePreviewScreen({
    @required this.imageType,
  });

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<CustomerOnboardingController>(
        builder: (onboardController) {
          if (AppConstants.REG_IMAGE_TYPE_NID_FRONT == imageType) {
            pageTitle = 'front_id_preview'.tr;
            imagePath = onboardController.nidFrontImageFile.path;
          } else if (AppConstants.REG_IMAGE_TYPE_NID_BACK == imageType) {
            pageTitle = 'back_id_preview'.tr;
            imagePath = onboardController.nidBackImageFile.path;
          } else if (AppConstants.REG_IMAGE_TYPE_CUSTOMER == imageType) {
            pageTitle = 'picture_preview'.tr;
            imagePath = onboardController.customerImageFile.path;
          }

          return Scaffold(
            backgroundColor: Colors.black,
            resizeToAvoidBottomInset: false,
            bottomNavigationBar: !onboardController.isLoading
                ? BottomWidget(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                            bottom:
                                SizeConfig.screenHeight * FooterTextPadding),
                        child: FooterButton(
                          title: 'use_this_photo'.tr,
                          onPress: () async {
                            if (AppConstants.REG_IMAGE_TYPE_NID_FRONT ==
                                imageType) {
                              Get.toNamed(
                                  RouteHelper.getCustomerRegNidCameraRoute(
                                      AppConstants.REG_IMAGE_TYPE_NID_BACK));
                            } else if (AppConstants.REG_IMAGE_TYPE_NID_BACK ==
                                imageType) {
                              bool _isSuccess =
                                  await onboardController.uploadNidPhotos();
                              if (_isSuccess) {
                                Get.toNamed(
                                    RouteHelper.getCustomerRegNidInfoRoute());
                              } else
                                Get.toNamed(
                                  RouteHelper.getTechnicalErrorRoute(
                                    'reg_second_step_failed_msg'.tr,
                                    'capture_nid_again'.tr,
                                    AppConstants.FROM_CUSTOMER_REG_SECOND_STEP,
                                  ),
                                );
                            } else if (AppConstants.REG_IMAGE_TYPE_CUSTOMER ==
                                imageType) {
                              bool _isSuccess = await onboardController
                                  .uploadCustomerPhotoWithData();
                              if (_isSuccess) {
                                Get.toNamed(RouteHelper
                                    .getCustomerRegSecondStepCompleteRoute());
                              } else
                                Get.toNamed(
                                  RouteHelper.getTechnicalErrorRoute(
                                    'customer_reg_second_step_failed_msg'.tr,
                                    'please_try_again'.tr,
                                    AppConstants.FROM_CUSTOMER_REG_SECOND_STEP,
                                  ),
                                );
                            }
                          },
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                            bottom:
                                SizeConfig.screenHeight * FooterTextPadding),
                        child: FooterButton(
                          textColor: PrimaryColor,
                          color: Colors.black,
                          borderColor: PrimaryColor,
                          title: 'take_a_new_one'.tr,
                          onPress: () {
                            Get.back();
                          },
                        ),
                      ),
                    ],
                  )
                : SizedBox(
                    height: 30,
                  ),
            body: !onboardController.isLoading
                ? SingleChildScrollView(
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
                                  color: Colors.white,
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                ),
                              ],
                            ),
                            SizedBox(
                              height: 20,
                            ),
                            TitleText(
                              text: pageTitle,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            SizedBox(
                              height: 20,
                            ),
                            Container(
                              height: AppConstants.REG_IMAGE_TYPE_CUSTOMER ==
                                      imageType
                                  ? SizeConfig.screenWidth - 160
                                  : AppConstants.REG_IMAGE_TYPE_SHOP ==
                                          imageType
                                      ? (SizeConfig.screenWidth - 100) * .75
                                      : (SizeConfig.screenWidth - 100) * .70,
                              width: AppConstants.REG_IMAGE_TYPE_CUSTOMER ==
                                      imageType
                                  ? SizeConfig.screenWidth - 160
                                  : SizeConfig.screenWidth - 100,
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.white),
                                //color: Colors.red,
                                borderRadius:
                                    BorderRadius.all(Radius.circular(10)),
                                image: DecorationImage(
                                  image: FileImage(File(imagePath)),
                                  fit: BoxFit.fitHeight,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 20,
                            ),
                            TitleText(
                              text: 'is_this_perfect'.tr,
                              fontSize: 22,
                              textAlign: TextAlign.center,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            SizedBox(height: 20),
                            TitleText(
                              text: 'is_this_perfect_msg'.tr,
                              fontSize: 14,
                              textAlign: TextAlign.center,
                              fontWeight: FontWeight.normal,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : Center(
                    child: Column(
                      children: [
                        SizedBox(
                          height: 100,
                        ),
                        SizedBox(
                          child: CircularProgressIndicator(
                            strokeWidth: 8,
                            color: PrimaryColor,
                            value: null,
                          ),
                          width: 200,
                          height: 200,
                        ),
                        SizedBox(
                          height: 40,
                        ),
                        Text(
                          "agent_nid_being_verified".tr,
                          style: TextStyle(
                            fontSize: 18.0,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }
}

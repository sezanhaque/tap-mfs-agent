import 'dart:io';

import 'package:agentapp/controller/registration_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/view/commonComponents/bottom_widget.dart';
import 'package:agentapp/view/commonComponents/custom_icon_button.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:agentapp/view/commonComponents/title_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RegistrationImagePreviewScreen extends StatelessWidget {
  final String? imageType;
  String? pageTitle;
  late String imagePath;

  RegistrationImagePreviewScreen({
    required this.imageType,
  });

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<RegistrationController>(
        builder: (regController) {
          if (AppConstants.REG_IMAGE_TYPE_NID_FRONT == imageType) {
            pageTitle = 'front_id_preview'.tr;
            imagePath = regController.nidFrontImageFile.path;
          } else if (AppConstants.REG_IMAGE_TYPE_NID_BACK == imageType) {
            pageTitle = 'back_id_preview'.tr;
            imagePath = regController.nidBackImageFile.path;
          } else if (AppConstants.REG_IMAGE_TYPE_SELFIE == imageType) {
            pageTitle = 'selfie_preview'.tr;
            imagePath = regController.selfieImageFile.path;
          } else if (AppConstants.REG_IMAGE_TYPE_SHOP == imageType) {
            pageTitle = 'photo_of_shop'.tr;
            imagePath = regController.shopImageFile.path;
          }

          return Scaffold(
            backgroundColor: Colors.black,
            resizeToAvoidBottomInset: false,
            bottomNavigationBar: !regController.isLoading
                ? BottomWidget(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                            bottom:
                                SizeConfig.screenHeight! * FooterTextPadding),
                        child: FooterButton(
                          title: 'use_this_photo'.tr,
                          onPress: () async {
                            if (AppConstants.REG_IMAGE_TYPE_NID_FRONT ==
                                imageType) {
                              Get.toNamed(RouteHelper.getRegNidCameraRoute(
                                  AppConstants.REG_IMAGE_TYPE_NID_BACK));
                            } else if (AppConstants.REG_IMAGE_TYPE_NID_BACK ==
                                imageType) {
                              bool _isSuccess =
                                  await regController.uploadNidPhotos();
                              if (_isSuccess) {
                                Get.toNamed(
                                  RouteHelper.getRegSuccessScreenRoute(
                                    'reg_second_step_success_msg'.tr,
                                    'next'.tr,
                                    AppConstants.FROM_REG_SECOND_STEP,
                                    "",
                                  ),
                                );
                              } else
                                Get.toNamed(
                                  RouteHelper.getTechnicalErrorRoute(
                                    'reg_second_step_failed_msg'.tr,
                                    'capture_nid_again'.tr,
                                    AppConstants.FROM_REG_SECOND_STEP,
                                  ),
                                );
                            } else if (AppConstants.REG_IMAGE_TYPE_SELFIE ==
                                imageType) {
                              Get.toNamed(
                                RouteHelper.getOtherInformationRoute(),
                              );
                            } else if (AppConstants.REG_IMAGE_TYPE_SHOP ==
                                imageType) {
                              Get.close(2);
                            }
                          },
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                            bottom:
                                SizeConfig.screenHeight! * FooterTextPadding),
                        child: FooterButton(
                          textColor: PrimaryColor,
                          color: Colors.black,
                          borderColor: PrimaryColor,
                          title: 'take_a_new_one'.tr,
                          onPress: () {
                            Get.offNamed(
                                RouteHelper.getRegNidCameraRoute(imageType));
                          },
                        ),
                      ),
                    ],
                  )
                : SizedBox(
                    height: 30,
                  ),
            body: PopScope(
              onPopInvokedWithResult: (didPop, result) => () async {
                if (didPop) {
                  onBackPressed();
                  return;
                }
              },
              child: !regController.isLoading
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  CustomIconButton(
                                    icon: Icons.arrow_back,
                                    color: Colors.white,
                                    onPressed: () {
                                      onBackPressed();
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
                                height: AppConstants.REG_IMAGE_TYPE_SELFIE ==
                                        imageType
                                    ? SizeConfig.screenWidth! - 160
                                    : AppConstants.REG_IMAGE_TYPE_SHOP ==
                                            imageType
                                        ? (SizeConfig.screenWidth! - 100) * .75
                                        : (SizeConfig.screenWidth! - 100) * .70,
                                width: AppConstants.REG_IMAGE_TYPE_SELFIE ==
                                        imageType
                                    ? SizeConfig.screenWidth! - 160
                                    : SizeConfig.screenWidth! - 100,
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
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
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
                            height: 100,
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
            ),
          );
        },
      ),
    );
  }

  void onBackPressed() {
    if (AppConstants.REG_IMAGE_TYPE_NID_FRONT == imageType) {
      Get.offNamed(RouteHelper.getRegNidCameraRoute(imageType));
    } else if (AppConstants.REG_IMAGE_TYPE_NID_BACK == imageType) {
      Get.offNamed(RouteHelper.getRegNidCameraRoute(imageType));
    } else if (AppConstants.REG_IMAGE_TYPE_SELFIE == imageType) {
      Get.back();
    } else if (AppConstants.REG_IMAGE_TYPE_SHOP == imageType) {
      Get.back();
    }
  }
}

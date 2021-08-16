import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/registration_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/view/screens/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/screens/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/title_text.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class RegistrationImagePreviewScreen extends StatelessWidget {
  final String imageType;
  String pageTitle;
  String imagePath;

  RegistrationImagePreviewScreen({
    @required this.imageType,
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
          } else {
            pageTitle = 'image_preview'.tr;
            imagePath = 'assets/image/nid_card.png';
          }

          return Scaffold(
            resizeToAvoidBottomInset: false,
            bottomNavigationBar: BottomWidget(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                      bottom: SizeConfig.screenHeight * FooterTextPadding),
                  child: FooterButton(
                    title: 'use_this_photo'.tr,
                    onPress: () async {
                      if (AppConstants.REG_IMAGE_TYPE_NID_FRONT == imageType) {
                        Get.toNamed(RouteHelper.getRegNidCameraRoute(
                            AppConstants.REG_IMAGE_TYPE_NID_BACK));
                      } else if (AppConstants.REG_IMAGE_TYPE_NID_BACK ==
                          imageType) {
                        bool _isSuccess = await regController.uploadNidPhotos();
                        if (_isSuccess) {
                          Get.toNamed(
                            RouteHelper.getRegSuccessScreenRoute(
                              'reg_second_step_success_msg'.tr,
                              'next_step'.tr,
                              AppConstants.FROM_REG_SECOND_STEP,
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
                      } else {}
                    },
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                      bottom: SizeConfig.screenHeight * FooterTextPadding),
                  child: FooterButton(
                    title: 'take_a_new_one'.tr,
                    onPress: () {
                      Get.back();
                    },
                  ),
                ),
              ],
            ),
            body: !regController.isLoading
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
                            ),
                            SizedBox(
                              height: 20,
                            ),
                            Container(
                              height: getProportionateScreenHeight(250),
                              //width: getProportionateScreenHeight(350),
                              decoration: BoxDecoration(
                                color: Colors.white,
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
                            ),
                            SizedBox(height: 20),
                            TitleText(
                              text: 'is_this_perfect_msg'.tr,
                              fontSize: 14,
                              textAlign: TextAlign.center,
                              fontWeight: FontWeight.normal,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : Center(
                    child: CircularPercentIndicator(
                      //circular progress indicator
                      radius: 300.0,
                      //radius for circle
                      lineWidth: 10.0,
                      //width of circle line
                      animation: true,
                      //animate when it shows progress indicator first
                      //percent: 60 / 100,
                      //vercentage value: 0.6 for 60% (60/100 = 0.6)
                      center: Text(
                        "agent_account_being_created".tr,
                        style: TextStyle(fontSize: 18.0),
                        textAlign: TextAlign.center,
                      ),
                      //center text, you can set Icon as well
                      backgroundColor: Colors.grey.withOpacity(.3),
                      //backround of progress bar
                      circularStrokeCap: CircularStrokeCap.round,
                      //corner shape of progress bar at start/end
                      progressColor: PrimaryColor, //progress bar color
                    ),
                  ),
          );
        },
      ),
    );
  }
}

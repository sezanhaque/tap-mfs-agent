import 'dart:io';

import 'package:agentapp/controller/customer_onboarding_controller.dart';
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

class CustomerRegImagePreviewScreen extends StatelessWidget {
  final String? imageType;
  String? pageTitle;
  late String imagePath;

  CustomerRegImagePreviewScreen({
    required this.imageType,
  });

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<CustomerOnboardingController>(
        builder: (onboardController) {
          if (AppConstants.REG_IMAGE_TYPE_NID_FRONT == imageType) {
            pageTitle = 'front_id_preview'.tr;
            imagePath = onboardController.nidFrontImageFile!.path;
          } else if (AppConstants.REG_IMAGE_TYPE_NID_BACK == imageType) {
            pageTitle = 'back_id_preview'.tr;
            imagePath = onboardController.nidBackImageFile!.path;
          } else if (AppConstants.REG_IMAGE_TYPE_CUSTOMER == imageType) {
            pageTitle = 'picture_preview'.tr;
            imagePath = onboardController.customerImageFile!.path;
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
                                SizeConfig.screenHeight! * FooterTextPadding),
                        child: FooterButton(
                          title: 'use_this_photo'.tr,
                          onPress: () async {
                            onNextEvent(onboardController);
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
                            onBackEvent();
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
                  onBackEvent();
                  return;
                }
              },
              child: !onboardController.isLoading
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
                                      onBackEvent();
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
                                    ? SizeConfig.screenWidth! - 160
                                    : AppConstants.REG_IMAGE_TYPE_SHOP ==
                                            imageType
                                        ? (SizeConfig.screenWidth! - 100) * .75
                                        : (SizeConfig.screenWidth! - 100) * .70,
                                width: AppConstants.REG_IMAGE_TYPE_CUSTOMER ==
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
            ),
          );
        },
      ),
    );
  }

  void onBackEvent() {
    if (AppConstants.REG_IMAGE_TYPE_CUSTOMER == imageType) {
      Get.offNamed(RouteHelper.getCustomerRegPhotoCameraRoute());
    } else if (AppConstants.REG_IMAGE_TYPE_NID_BACK == imageType) {
      Get.offNamed(
        RouteHelper.getCustomerRegNidCameraRoute(
          AppConstants.REG_IMAGE_TYPE_NID_BACK,
        ),
      );
    } else {
      Get.offNamed(
        RouteHelper.getCustomerRegNidCameraRoute(
          AppConstants.REG_IMAGE_TYPE_NID_FRONT,
        ),
      );
    }
  }

  Future<void> onNextEvent(CustomerOnboardingController controller) async {
    if (AppConstants.REG_IMAGE_TYPE_NID_FRONT == imageType) {
      Get.offNamed(
        RouteHelper.getCustomerRegNidCameraRoute(
          AppConstants.REG_IMAGE_TYPE_NID_BACK,
        ),
      );
    } else if (AppConstants.REG_IMAGE_TYPE_NID_BACK == imageType) {
      bool _isSuccess = await controller.uploadNidPhotos();
      if (_isSuccess) {
        Get.offNamed(RouteHelper.getCustomerRegNidInfoRoute());
      } else {
        Get.offNamed(
          RouteHelper.getTechnicalErrorRoute(
            controller.apiResponseMessage,
            'capture_nid_again'.tr,
            AppConstants.CUST_REG_NID_STEP,
          ),
        );
        controller.apiResponseMessage = "";
      }
    } else if (AppConstants.REG_IMAGE_TYPE_CUSTOMER == imageType) {
      bool _isSuccess = await controller.submitCustomerKycReg();
      if (_isSuccess) {
        Get.offNamed(RouteHelper.getCustomerRegSecondStepCompleteRoute());
      } else {
        Get.offNamed(
          RouteHelper.getTechnicalErrorRoute(
            controller.apiResponseMessage ?? "something_went_wrong".tr,
            'please_try_again'.tr,
            AppConstants.CUST_REG_PHOTO_STEP,
          ),
        );
        controller.apiResponseMessage = "";
      }
    }
  }
}

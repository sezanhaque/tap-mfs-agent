import 'package:agentapp/controller/auth_controller.dart';
import 'package:agentapp/controller/splash_controller.dart';
import 'package:agentapp/controller/theme_controller.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/util/styles.dart';
import 'package:agentapp/view/commonComponents/confirmation_dialog.dart';
import 'package:agentapp/view/screens/profile/widget/profile_bg_widget.dart';
import 'package:agentapp/view/screens/profile/widget/profile_button.dart';
import 'package:agentapp/view/screens/profile/widget/profile_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.find<AuthController>().getProfile();

    return Scaffold(
      backgroundColor: Theme.of(context).cardColor,
      body: GetBuilder<AuthController>(
        builder: (authController) {
          return authController.profileModel == null
              ? Center(child: CircularProgressIndicator())
              : ProfileBgWidget(
                  backButton: false,
                  circularImage: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        width: 2,
                        color: Theme.of(context).cardColor,
                      ),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: ClipOval(
                      child: FadeInImage.assetNetwork(
                        placeholder: ImageConstants.placeholder,
                        image:
                            '${Get.find<SplashController>().configModel!.baseUrls!.deliveryManImageUrl}'
                            '/${authController.profileModel != null ? authController.profileModel!.image : ''}',
                        height: 80,
                        width: 80,
                        fit: BoxFit.cover,
                        imageErrorBuilder: (c, o, s) => Image.asset(
                          ImageConstants.placeholder,
                          height: 80,
                          width: 80,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  mainWidget: SingleChildScrollView(
                    physics: BouncingScrollPhysics(),
                    child: Center(
                      child: Container(
                        width: 1170,
                        color: Theme.of(context).cardColor,
                        padding: EdgeInsets.all(Dimensions.PADDING_SIZE_SMALL),
                        child: Column(
                          children: [
                            Text(
                              '${authController.profileModel!.fName} ${authController.profileModel!.lName}',
                              style: robotoMedium.copyWith(
                                fontSize: Dimensions.FONT_SIZE_LARGE,
                              ),
                            ),
                            SizedBox(height: 30),
                            Row(
                              children: [
                                ProfileCard(
                                  title: 'since_joining'.tr,
                                  data:
                                      '${authController.profileModel!.memberSinceDays} ${'days'.tr}',
                                ),
                                SizedBox(width: Dimensions.PADDING_SIZE_SMALL),
                                ProfileCard(
                                  title: 'total_order'.tr,
                                  data: authController.profileModel!.orderCount
                                      .toString(),
                                ),
                              ],
                            ),
                            SizedBox(height: 30),
                            ProfileButton(
                              icon: Icons.dark_mode,
                              title: 'dark_mode'.tr,
                              isButtonActive: Get.isDarkMode,
                              onTap: () {
                                Get.find<ThemeController>().toggleTheme();
                              },
                            ),
                            SizedBox(height: Dimensions.PADDING_SIZE_SMALL),
                            ProfileButton(
                              icon: Icons.notifications,
                              title: 'notification'.tr,
                              isButtonActive: authController.notification,
                              onTap: () {
                                authController.setNotificationActive(
                                  !authController.notification,
                                );
                              },
                            ),
                            SizedBox(height: Dimensions.PADDING_SIZE_SMALL),
                            ProfileButton(
                              icon: Icons.lock,
                              title: 'change_password'.tr,
                              onTap: () {
                                //Get.toNamed(RouteHelper.getResetPasswordRoute('', '', 'password-change'));
                              },
                            ),
                            SizedBox(height: Dimensions.PADDING_SIZE_SMALL),
                            ProfileButton(
                              icon: Icons.settings,
                              title: 'profile_settings'.tr,
                              onTap: () {
                                //Get.toNamed(RouteHelper.getUpdateProfileRoute());
                              },
                            ),
                            SizedBox(height: Dimensions.PADDING_SIZE_SMALL),
                            ProfileButton(
                              icon: Icons.logout,
                              title: 'logout'.tr,
                              onTap: () {
                                Get.back();
                                Get.dialog(
                                  ConfirmationDialog(
                                    icon: ImageConstants.support,
                                    description: 'are_you_sure_to_logout'.tr,
                                    onYesPressed: () {
                                      Get.find<AuthController>()
                                          .clearSharedData();
                                      if (GetPlatform.isWeb) {
                                        Get.offAllNamed(
                                          RouteHelper.getInitialRoute(),
                                        );
                                      } else {
                                        Get.offAllNamed(
                                          RouteHelper.getSignInRoute(""),
                                        );
                                      }
                                    },
                                  ),
                                );
                              },
                            ),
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

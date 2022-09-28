import 'package:agentapp/controller/about_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/bottom_widget.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:agentapp/view/commonComponents/custom_text_field.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';

class AboutScreen extends StatefulWidget {
  @override
  _AboutScreenState createState() => _AboutScreenState();
}

Widget TypeCell(text) {
  return Container(
    height: 50,
    padding: EdgeInsets.symmetric(horizontal: 13),
    decoration: BoxDecoration(
        color: Green100,
        border: Border.all(width: 1, color: Green500),
        borderRadius: BorderRadiusMedium),
    child: Row(
      children: [
        Text(text),
      ],
    ),
  );
}

class _AboutScreenState extends State<AboutScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'about_us'.tr,
        actionButtons: [],
      ),
      body: SafeArea(
        child: GetBuilder<AboutController>(builder: (aboutController) {
          return SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.only(
                  left: AppLeftPadding, right: AppRightPadding, top: 30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    child: TypeCell('about_us'.tr),
                    onTap: () => {
                      aboutController.webViewUrl = AppConstants.ABOUT_LINK,
                      aboutController.title = 'about_us'.tr,
                      Get.toNamed(RouteHelper.getAboutWebView()),
                    },
                  ),
                  SpaceVerticalMedium(),
                  InkWell(
                    child: TypeCell('visit_our_website'.tr),
                    onTap: () => {
                      aboutController.webViewUrl =
                          AppConstants.VISIT_WEB_SITE_LINK,
                      aboutController.title = 'visit_our_website'.tr,
                      Get.toNamed(RouteHelper.getAboutWebView()),
                    },
                  ),
                  SpaceVerticalMedium(),
                  InkWell(
                    child: TypeCell('terms_and_conditions'.tr),
                    onTap: () => {
                      aboutController.webViewUrl =
                          AppConstants.TERMS_AND_CONDITIONS_URL,
                      aboutController.title = 'terms_and_conditions'.tr,
                      Get.toNamed(RouteHelper.getAboutWebView()),
                    },
                  ),
                  SpaceVerticalMedium(),
                  InkWell(
                    child: TypeCell('privacy_policy'.tr),
                    onTap: () => {
                      aboutController.webViewUrl =
                          AppConstants.PRIVACY_POLICY_LINK,
                      aboutController.title = 'privacy_policy'.tr,
                      Get.toNamed(RouteHelper.getAboutWebView()),
                    },
                  ),
                ],
              ),
            ),
          );
        }),
      ),
      // bottomNavigationBar: BottomWidget(
      //   children: [
      //     Padding(
      //       padding: EdgeInsets.only(
      //           bottom: SizeConfig.screenHeight * FooterTextPadding),
      //       child: FooterButton(
      //         title: 'next'.tr,
      //         onPress: () {},
      //       ),
      //     ),
      //   ],
      // ),
    );
  }
}

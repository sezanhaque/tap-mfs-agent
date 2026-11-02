import 'package:agentapp/services/telemetry.dart';
import 'package:agentapp/controller/localization_controller.dart';
import 'package:agentapp/controller/user_status_controller.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/view/screens/home/side_menu_list_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class SideMenu extends StatefulWidget {
  const SideMenu({super.key});

  @override
  SideMenuState createState() => SideMenuState();
}

class SideMenuState extends State<SideMenu> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<UserStatusController>(
      builder: (userStatusController) {
        return Scaffold(
          body: Row(
            children: [
              Container(
                color: Colors.white,
                height: MediaQuery.of(context).size.height,
                width: MediaQuery.of(context).size.width * .75,
                child: Padding(
                  padding: EdgeInsets.only(left: 25, top: 25, bottom: 25),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 50),

                      // SvgPicture.asset("assets/icons/tap_drawer_icon.svg"),
                      Container(
                        height: 54.00,
                        width: 54,
                        decoration: BoxDecoration(
                          color: Colors.red,
                          image: DecorationImage(
                            image: AssetImage(ImageConstants.logo_jpeg),
                            fit: BoxFit.fitHeight,
                          ),
                        ),
                      ),
                      // SvgPicture.asset(
                      //   ImageConstants.logo,
                      //   height: 54.00,
                      // ),
                      SizedBox(height: 10),
                      Text(
                        userStatusController.getUserName(),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        userStatusController.getUserMobile(),
                        style: TextStyle(color: Colors.grey.shade500),
                      ),
                      SizedBox(height: 10),
                      Divider(thickness: 2, color: Colors.black12),
                      SideMenuList(userStatusController),
                      SizedBox(height: 25),
                      Text(
                        "version".tr,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                color: Colors.green.shade600,
                height: MediaQuery.of(context).size.height,
                width: MediaQuery.of(context).size.width * .25,
                child: Column(
                  children: [
                    SizedBox(height: 80),
                    GestureDetector(
                      child: SvgPicture.asset(
                        "assets/icons/ic_close_outline.svg",
                      ),
                      onTap: () {
                        Navigator.pop(context);
                      },
                    ),
                    SizedBox(height: 20),
                    GetBuilder<LocalizationController>(
                      builder: (localizationController) {
                        // Show the language to switch to
                        int nextIndex = localizationController.getNewIndex();
                        String nextLanguage = AppConstants.languages[nextIndex].languageName ?? '';
                        return ElevatedButton(
                          onPressed: () {
                            localizationController.toggleLanguage();
                          },
                          style: ButtonStyle(
                            foregroundColor: WidgetStateColor.resolveWith(
                              (state) => Colors.white,
                            ),
                            backgroundColor: WidgetStateColor.resolveWith(
                              (states) => Colors.green,
                            ),
                            shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                              RoundedRectangleBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(8.0),
                                ),
                                side: BorderSide(color: Colors.white),
                              ),
                            ),
                          ),
                          child: Text(
                            nextLanguage,
                            style: TextStyle(fontSize: 12),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

Widget SideMenuList(UserStatusController controller) {
  return Expanded(
    child: ListView(
      children: [
        SideMenuItem(
          icon: "assets/icons/ic_change_pin.svg",
          text: "text_change_pin".tr,
          onTap: () => Get.toNamed(RouteHelper.getPinChange()),
        ),
        SideMenuItem(
          onTap: () => launchUrl(
            Uri.parse("tel://16733"),
            mode: LaunchMode.externalApplication,
          ),
          icon: "assets/icons/ic_customer_care.svg",
          text: "text_side_menu_customer_care".tr,
        ),
        SideMenuItem(
          icon: ImageConstants.ICON_TOKEN_HISTORY,
          text: "token_history".tr,
          onTap: () => Get.toNamed(RouteHelper.getTokenServiceListRoute()),
        ),
        SideMenuItem(
          icon: "assets/icons/ic_about.svg",
          text: "about_us".tr,
          onTap: () => Get.toNamed(RouteHelper.getAbout()),
        ),
        SideMenuItem(
          icon: "assets/icons/ic_logout.svg",
          text: "text_side_menu_logout".tr,
          onTap: () {
            Telemetry.logout();
            controller.logout();
          },
        ),
      ],
    ),
  );
}

import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get/get_utils/get_utils.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showLeadingIcon;
  final String leadingIconPath;
  final VoidCallback onLeadingIconPressed;
  final int timesToBack;
  final List<Widget> actionButtons;

  CustomAppBar({
    @required this.title,
    this.showLeadingIcon = true,
    this.leadingIconPath,
    this.onLeadingIconPressed,
    this.timesToBack = 0,
    this.actionButtons,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 3,
      toolbarHeight: 52,
      centerTitle: false,
      titleSpacing: 0.0,
      automaticallyImplyLeading: false,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          showLeadingIcon
              ? InkWell(
                  onTap: () {
                    /*=> onLeadingIconPressed != null
                  ? onLeadingIconPressed
                  : Get.back(),*/
                    if (timesToBack == 0)
                      Get.back();
                    else
                      Get.close(timesToBack);
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(left: 15.0),
                    child: leadingIconPath != null
                        ? AssetImage(leadingIconPath)
                        : Icon(
                            Icons.arrow_back,
                            color: Colors.green,
                            size: 28,
                          ),
                  ),
                )
              : null,
          Padding(
            padding: const EdgeInsets.only(left: 10.0),
            child: Text(
              title,
              style:
                  TextStyle(color: SubTextColor, fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ),
      // leading: showLeadingIcon
      //     ? InkWell(
      //         onTap: () {
      //           /*=> onLeadingIconPressed != null
      //             ? onLeadingIconPressed
      //             : Get.back(),*/
      //           if (timesToBack == 0)
      //             Get.back();
      //           else
      //             Get.close(timesToBack);
      //         },
      //         child: Padding(
      //           padding: const EdgeInsets.only(left: 15.0),
      //           child: leadingIconPath != null
      //               ? AssetImage(leadingIconPath)
      //               : Icon(
      //                   Icons.arrow_back,
      //                   color: Colors.green,
      //                   size: 28,
      //                 ),
      //         ),
      //       )
      //     : null,
      actions: actionButtons != null
          ? [
              ...actionButtons,
              Padding(
                  padding: EdgeInsets.only(right: AppRightPadding),
                  child: SizedBox.shrink())
            ]
          : <Widget>[
              GestureDetector(
                // padding: EdgeInsets.zero,
                child: SvgPicture.asset(
                  ImageConstants.home_solid,
                  color: SubTextColor,
                ),
                onTap: () {
                  Get.offAllNamed(RouteHelper.getDashboardRoute());
                },
              ),
              Padding(
                  padding: EdgeInsets.only(right: AppRightPadding),
                  child: SizedBox.shrink()),
            ],
    );
  }

  @override
  Size get preferredSize => Size(1170, GetPlatform.isDesktop ? 70 : 52);
}

import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileBgWidget extends StatelessWidget {
  final Widget circularImage;
  final Widget mainWidget;
  final bool backButton;
  
  const ProfileBgWidget({
    super.key,
    required this.mainWidget,
    required this.circularImage,
    required this.backButton,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            SizedBox(
              width: context.width,
              height: 250,
              child: Center(
                child: Image.asset(
                  ImageConstants.profile_bg,
                  height: 248,
                  width: 1170,
                  fit: BoxFit.fill,
                ),
              ),
            ),
            Positioned(
              top: 200,
              left: 0,
              right: 0,
              bottom: 0,
              child: Center(
                child: Container(
                  width: 1170,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    color: Theme.of(context).cardColor,
                  ),
                ),
              ),
            ),
            backButton
                ? Positioned(
                    top: MediaQuery.of(context).padding.top,
                    left: 10,
                    child: IconButton(
                      icon: Icon(
                        Icons.arrow_back_ios,
                        color: Theme.of(context).cardColor,
                        size: 20,
                      ),
                      onPressed: () => Get.back(),
                    ),
                  )
                : SizedBox(),
            Positioned(
              top: MediaQuery.of(context).padding.top + 10,
              left: 0,
              right: 0,
              child: Text(
                'profile'.tr,
                textAlign: TextAlign.center,
                style: robotoRegular.copyWith(
                  fontSize: Dimensions.FONT_SIZE_LARGE,
                  color: Theme.of(context).cardColor,
                ),
              ),
            ),
            Positioned(top: 160, left: 0, right: 0, child: circularImage),
          ],
        ),
        Expanded(child: mainWidget),
      ],
    );
  }
}

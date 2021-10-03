import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/dimensions.dart';
import 'package:mfs_agent/util/image_constants.dart';

import 'card.dart';

class AppDialog extends StatelessWidget {
  final Function onClose;
  final Widget child;
  final EdgeInsets padding;
  final bool isDismissible;
  AppDialog(
      {this.onClose,
      this.child,
      this.padding = const EdgeInsets.all(10),
      this.isDismissible = true});
  // LayoutBuilder(
  // builder: (BuildContext lcontext, BoxConstraints lconstraints) =>

  @override
  Widget build(BuildContext context) {
    return Dialog(
        insetPadding: const EdgeInsets.all(20.0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Stack(
          children: [
            this.isDismissible
                ? Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                        child: Container(
                      child: GestureDetector(
                          onTap: () {
                            if (onClose != null) {
                              onClose();
                            } else
                              Get.back();
                          },
                          child: Icon(Icons.close)),
                    )),
                  )
                : SizedBox.shrink(),
            Padding(
              padding: const EdgeInsets.only(top: 28.0),
              child: Container(
                child: SingleChildScrollView(
                    physics: ScrollPhysics(),
                    child: Container(
                        child: Padding(
                      padding: padding,
                      child: child,
                    ))),
              ),
            ),
          ],
        ));
  }
}

void showProcessingDialog({String bodyText = 'Processing'}) {
  Get.dialog(
      WillPopScope(
        onWillPop: () {},
        child: AppDialog(
          isDismissible: false,
          child: Center(
            child: (Column(
              children: [
                Container(
                  height: 83,
                  width: 83,
                  child: Center(
                      child: CupertinoActivityIndicator(
                    radius: 50,
                  )),
                ),
                SpaceVerticalExtraLarge(),
                Text(bodyText),
                SpaceVerticalExtraLarge(),
              ],
            )),
          ),
        ),
      ),
      barrierDismissible: false);
}

void showSuccessDialog(Widget content) {
  Get.dialog(
      WillPopScope(
        onWillPop: () => Get.offAllNamed(RouteHelper.getDashboardRoute()),
        child: AppDialog(
          isDismissible: true,
          onClose: () => Get.back(),
          // Get.offAllNamed(RouteHelper.getDashboardRoute()),
          child: Container(
            child: LayoutBuilder(
              builder: (BuildContext lcontext, BoxConstraints lconstraints) =>
                  Container(
                color: Colors.pink,
                // constraints: BoxConstraints(
                //     minHeight: 100,
                //     minWidth: double.infinity,
                //     maxHeight: lcontext.height - 117),
                // height: ,
                child: Column(
                  children: [
                    Container(
                      height: 83,
                      width: 83,
                      decoration: BoxDecoration(
                          color: Colors.white,
                          // shape: BoxShape.circle,
                          borderRadius: BorderRadius.all(Radius.circular(100)),
                          border: Border.all(width: 4, color: PrimaryColor)),
                      child: Icon(
                        Icons.done,
                        color: PrimaryColor,
                        size: 48,
                      ),
                    ),
                    ListView(
                      shrinkWrap: true,
                      children: [
                        SpaceVerticalMedium(),
                        content,
                        content,
                        content,
                        content,
                        // content,
                        // content,
                        // content,
                        // content,
                        // content,
                        // content,
                        // content,
                        // content,
                        // content,
                        // content,
                        // content,
                        // content,
                        // content,
                        // content,
                        // content,
                        // content,
                        SpaceVerticalMedium(),
                      ],
                    ),
                    Container(
                      alignment: Alignment.bottomCenter,
                      child: Icon(
                        Icons.home,
                        color: PrimaryColor,
                        size: 36,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      barrierDismissible: false);
}

void showMessageDialog(
    {bool isError = false,
    String message,
    String footerText,
    Function onClose = null}) {
  Get.dialog(
      WillPopScope(
        onWillPop: () => onClose != null ? onClose() : {Get.back()},
        child: AppDialog(
          isDismissible: false,
          padding: EdgeInsets.only(top: 10),
          child: Container(
            child: Container(
              constraints: BoxConstraints(
                minHeight: 100,
                minWidth: double.infinity,
              ),
              child: Container(
                  // color: Colors.red,
                  child: Column(
                children: [
                  Container(
                      // color: Colors.pink,
                      child: SvgPicture.asset(
                    isError
                        ? ImageConstants.TRNS_ALERT
                        : ImageConstants.SUCCESS,
                    height: 125,
                    fit: BoxFit.fitHeight,
                  )),
                  SpaceVerticalMedium(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      message,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SpaceVerticalMedium(),
                  GestureDetector(
                    onTap: () => onClose != null ? onClose() : {Get.back()},
                    child: CardWrap(
                      cardWidth: double.maxFinite,
                      cardHeight: 51,
                      color: isError ? ErrorColor : PrimaryColor,
                      child: Container(
                        child: Center(
                            child: Text(
                          footerText != null ? footerText : 'try_again'.tr,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: Dimensions.FONT_SIZE_LARGE,
                              color: BtnTextColor),
                        )),
                      ),
                    ),
                  )
                ],
              )),
            ),
          ),
        ),
      ),
      barrierDismissible: false);
}

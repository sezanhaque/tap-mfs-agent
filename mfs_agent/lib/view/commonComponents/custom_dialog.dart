import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../util/dimensions.dart';
import 'card.dart';

class AppDialog extends StatelessWidget {
  final Function? onClose;
  final Widget? child;
  final Widget? bottomWidget;
  final EdgeInsets padding;
  final bool isDismissible;
  final bool isTrnsactionSuccess;

  AppDialog(
      {this.onClose,
      this.child,
      this.bottomWidget,
      this.isTrnsactionSuccess = false,
      this.padding = const EdgeInsets.all(10),
      this.isDismissible = true});
  // LayoutBuilder(
  // builder: (BuildContext lcontext, BoxConstraints lconstraints) =>
  EdgeInsetsGeometry getPadding() {
    return this.isTrnsactionSuccess
        ? const EdgeInsets.only(top: 28.0, bottom: 70)
        : const EdgeInsets.only(top: 28.0, bottom: 51);
  }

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
                              onClose!();
                            } else
                              Get.back();
                          },
                          child: Icon(Icons.close)),
                    )),
                  )
                : SizedBox.shrink(),
            Padding(
              padding: bottomWidget != null
                  ? getPadding()
                  : const EdgeInsets.only(top: 28.0, bottom: 0),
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
            bottomWidget != null
                ? Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      decoration: BoxDecoration(
                          color: Colors.white,
                          // shape: BoxShape.circle,
                          borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(100),
                              bottomRight: Radius.circular(100))),
                      height: this.isTrnsactionSuccess ? 70 : 51,
                      width: double.maxFinite,
                      child: bottomWidget,
                    )
                    // Text("tototototto"),
                    ,
                  )
                : SizedBox.shrink(),
          ],
        ));
  }
}

/// Shows a message dialog with a custom footer and body content.
void showMessageDialog(
    {bool isError = false,
    Color? footerBgColor,
    Widget? bodyContent,
    bool isDismissible = false,
    Widget? footerContent,
    bool isTrnsactionSuccess = false,
    Function? footerWidgetOnTap,
    String? bodyIcon,
    Function? onClose = null,
    bool canPop = true}) {
  if (bodyIcon == null) {
    if (isError)
      bodyIcon = ImageConstants.TRNS_ALERT;
    else
      bodyIcon = ImageConstants.SUCCESS;
  }
  Get.dialog(
      PopScope(
        canPop: canPop,
        onPopInvokedWithResult: (didPop, result) => () async {
          if (onClose != null) {
            onClose();
          }
          return false;
        },
        child: AppDialog(
          isTrnsactionSuccess: isTrnsactionSuccess,
          isDismissible: isDismissible,
          padding: EdgeInsets.only(top: 10),
          bottomWidget: footerContent != null
              ? GestureDetector(
                  onTap: () => footerWidgetOnTap != null
                      ? footerWidgetOnTap()
                      : Get.back(),
                  child: CardWrap(
                      cardWidth: double.maxFinite,
                      color: footerBgColor,
                      child: Container(
                        child: Center(
                          child: footerContent,
                        ),
                      )))
              : SizedBox.shrink(),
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
                    bodyIcon,
                    height: 125,
                    fit: BoxFit.fitHeight,
                  )),
                  SpaceVerticalMedium(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: bodyContent,
                    // bodyContent,
                  ),
                  SpaceVerticalMedium(),
                ],
              )),
            ),
          ),
        ),
      ),
      barrierDismissible: false);
}

/// Shows a success dialog with a custom footer and body content.
///
/// This dialog is used to indicate successful operations, such as transactions.
///
/// @param [onClose] Callback function to execute when the dialog is closed.
///
/// @param [bodyContent] The content to display in the body of the dialog.
///
/// @param [footerContent] The content to display in the footer of the dialog.
///
/// @param [footerWidgetOnTap] Callback function for the footer widget tap event.
///
/// @author [Sayedul Haque Sarker] [sezansarker@gmail.com]
void showSuccessDialog(
    {required VoidCallback onClose,
    required Widget bodyContent,
    Widget? footerContent,
    Function? footerWidgetOnTap}) {
  showMessageDialog(
      canPop: false,
      onClose: onClose,
      isDismissible: false,
      isError: false,
      isTrnsactionSuccess: true,
      bodyContent: bodyContent,
      footerContent: footerContent ??
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                ImageConstants.home_solid,
                width: 30,
                colorFilter: ColorFilter.mode(PrimaryColor, BlendMode.srcIn),
              ),
              Text(
                'home'.tr,
                style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_LARGE, color: PrimaryColor),
              ),
              SpaceVerticalSmall()
            ],
          ),
      footerWidgetOnTap: footerWidgetOnTap ?? onClose);
}

/// Shows an error dialog with a custom message and footer.
///
/// This dialog is used to indicate error situations.
///
/// @param [message] The error message to display in the dialog.
///
/// @param [isError] Indicates if the dialog represents an error state.
///
/// @param [footerWidgetOnTap] Callback function for the footer widget tap event.
///
/// @param [onClose] Callback function to execute when the dialog is closed.
///
/// @param [isDismissible] Indicates if the dialog can be dismissed by tapping outside of it.
///
/// @author [Sayedul Haque Sarker] [sezansarker@gmail.com]
void showErrorDialogMessage(
    {String? message,
    bool isError = true,
    Function? footerWidgetOnTap,
    Function? onClose,
    bool isDismissible = true}) {
  showMessageDialog(
      isError: isError,
      isDismissible: isDismissible,
      onClose: onClose ??
          () {
            Get.back();
          },
      bodyContent: Text(message ?? 'something_went_wrong'.tr,
          textAlign: TextAlign.center),
      footerContent: Text(
        'back'.tr,
        style: TextStyle(
            fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
      ),
      footerBgColor: ErrorColor,
      footerWidgetOnTap: footerWidgetOnTap ??
          () {
            Get.back();
          });
}

/// Shows a processing dialog with a circular progress indicator.
///
/// @param [message] The message to display in the dialog.
///
/// @author [Sayedul Haque Sarker] [sezansarker@gmail.com]
void showtProcessingDialog({String message = "processing"}) {
  Get.dialog(
      PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) => () async {
          if (didPop) {
            return;
          }
        },
        child: AppDialog(
          isDismissible: false,
          child: Center(
            child: (Column(
              children: [
                Container(
                  height: 83,
                  width: 83,
                  decoration: BoxDecoration(
                      color: Colors.white,
                      // shape: BoxShape.circle,
                      borderRadius: BorderRadius.all(Radius.circular(100)),
                      border: Border.all(width: 4, color: PrimaryColor)),
                  child: Center(child: CircularProgressIndicator()),
                ),
                SpaceVerticalMedium(),
                Text("${'$message'.tr}"),
                SpaceVerticalMedium(),
              ],
            )),
          ),
        ),
      ),
      barrierDismissible: false);
}

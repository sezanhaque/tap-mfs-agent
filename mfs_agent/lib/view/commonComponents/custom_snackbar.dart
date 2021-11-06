import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/dimensions.dart';

void showCustomSnackBar(String message, {bool isError = true}) {
  if (message == null || message.isBlank) message = " ";

  Get.showSnackbar(
    GetBar(
      backgroundColor: isError ? Colors.red : Colors.green,
      message: message,
      duration: Duration(seconds: 3),
      snackStyle: SnackStyle.FLOATING,
      margin: EdgeInsets.all(Dimensions.PADDING_SIZE_SMALL),
      borderRadius: 10,
      isDismissible: true,
      dismissDirection: SnackDismissDirection.HORIZONTAL,
    ),
  );
}

void showSnackBar(
    {String title,
    @required String message,
    @required int type,
    IconData icon = Icons.chevron_right,
    SnackPosition position = SnackPosition.BOTTOM,
    Function onPressed}) {
  var backgroundColor;

  if (message == null || message.isBlank) message = " ";

  if (type == SnackbarType.Success.index) {
    backgroundColor = PrimaryColor;
  } else if (type == SnackbarType.Information.index) {
    backgroundColor = Blue500;
  } else if (type == SnackbarType.Warning.index) {
    backgroundColor = Yellow400;
  } else if (type == SnackbarType.Failed.index) {
    backgroundColor = ErrorColor;
  }

  Get.showSnackbar(GetBar(
    title: title,
    message: message,
    backgroundColor: backgroundColor,
    duration: Duration(seconds: 3),
    snackStyle: SnackStyle.FLOATING,
    borderRadius: 0,
    isDismissible: true,
    dismissDirection: SnackDismissDirection.HORIZONTAL,
    snackPosition: position,
    mainButton: (onPressed != null)
        ? ElevatedButton(
            onPressed: onPressed,
            child: Icon(
              icon,
              color: backgroundColor,
              size: Dimensions.PADDING_SIZE_EXTRA_LARGE,
            ),
            style: ElevatedButton.styleFrom(
              shape: CircleBorder(),
              primary: Colors.white,
            ))
        : null,
  ));
}

import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Helper function to safely show snackbar with overlay check
void _safeShowSnackbar(GetSnackBar snackBar) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    try {
      final context = Get.context;
      if (context == null) return;

      // Check if overlay is available before showing snackbar
      final overlay = Overlay.maybeOf(context);
      if (overlay == null) {
        // Fallback: Use ScaffoldMessenger if available
        final scaffoldMessenger = ScaffoldMessenger.maybeOf(context);
        if (scaffoldMessenger != null) {
          scaffoldMessenger.clearSnackBars();
          scaffoldMessenger.showSnackBar(
            SnackBar(
              content: Text(snackBar.message ?? ''),
              backgroundColor: snackBar.backgroundColor,
              duration: snackBar.duration ?? const Duration(seconds: 3),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }
        return;
      }

      Get.showSnackbar(snackBar);
    } catch (e) {
      debugPrint('Error showing snackbar: $e');
    }
  });
}

void showCustomSnackBar(String? message, {bool isError = true}) {
  if (message == null || message.isBlank!) message = " ";

  _safeShowSnackbar(
    GetSnackBar(
      backgroundColor: isError ? Colors.red : Colors.green,
      message: message,
      duration: Duration(seconds: 3),
      snackStyle: SnackStyle.FLOATING,
      margin: EdgeInsets.all(Dimensions.PADDING_SIZE_SMALL),
      borderRadius: 10,
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
    ),
  );
}

void showSnackBar({
  String? title,
  required String? message,
  required int type,
  IconData icon = Icons.chevron_right,
  SnackPosition position = SnackPosition.BOTTOM,
  Function? onPressed,
}) {
  Color backgroundColor = Colors.black;

  if (message == null || message.isBlank!) message = " ";

  if (type == SnackbarType.Success.index) {
    backgroundColor = PrimaryColor;
  } else if (type == SnackbarType.Information.index) {
    backgroundColor = Blue500;
  } else if (type == SnackbarType.Warning.index) {
    backgroundColor = Yellow400;
  } else if (type == SnackbarType.Failed.index) {
    backgroundColor = ErrorColor;
  }

  _safeShowSnackbar(
    GetSnackBar(
      title: title,
      message: message,
      backgroundColor: backgroundColor,
      duration: Duration(seconds: 3),
      snackStyle: SnackStyle.FLOATING,
      borderRadius: 0,
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
      snackPosition: position,
      mainButton: (onPressed != null)
          ? ElevatedButton(
              onPressed: onPressed as void Function()?,
              style: ElevatedButton.styleFrom(
                shape: CircleBorder(),
                backgroundColor: Colors.white,
              ),
              child: Icon(
                icon,
                color: backgroundColor,
                size: Dimensions.PADDING_SIZE_EXTRA_LARGE,
              ),
            )
          : null,
    ),
  );
}

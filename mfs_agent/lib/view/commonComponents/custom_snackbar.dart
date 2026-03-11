import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void _safeShowMaterialSnackBar({
  String? title,
  required String message,
  required Color backgroundColor,
  Duration duration = const Duration(seconds: 3),
  bool showAtTop = false,
  Widget? action,
}) {
  final context = Get.context;
  if (context == null) {
    debugPrint('Snackbar: No context available. Message: $message');
    return;
  }

  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) {
    debugPrint('Snackbar: No ScaffoldMessenger found. Message: $message');
    return;
  }

  messenger.clearSnackBars();

  final content = title != null && title.isNotEmpty
      ? Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: Dimensions.FONT_SIZE_DEFAULT,
              ),
            ),
            SizedBox(height: 4),
            Text(
              message,
              style: TextStyle(color: Colors.white),
            ),
          ],
        )
      : Text(message, style: TextStyle(color: Colors.white));

  messenger.showSnackBar(
    SnackBar(
      content: content,
      backgroundColor: backgroundColor,
      duration: duration,
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.all(Dimensions.PADDING_SIZE_SMALL),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      dismissDirection: DismissDirection.horizontal,
      action: action != null
          ? SnackBarAction(
              label: '',
              onPressed: () {},
              textColor: Colors.transparent,
            )
          : null,
    ),
  );
}

void showCustomSnackBar(String? message, {bool isError = true}) {
  if (message == null || message.isBlank!) message = " ";

  _safeShowMaterialSnackBar(
    message: message!,
    backgroundColor: isError ? Colors.red : Colors.green,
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

  _safeShowMaterialSnackBar(
    title: title,
    message: message!,
    backgroundColor: backgroundColor,
  );
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

void showCustomBottomSheet(Widget widget) {
  Get.bottomSheet(
    widget,
    barrierColor: Colors.white24,
    backgroundColor: Colors.white,
    isDismissible: false,
    shape: RoundedRectangleBorder(
      side: BorderSide.none,
      borderRadius: BorderRadius.circular(
        5.0,
      ),
    ),
    enableDrag: false,
  );
}

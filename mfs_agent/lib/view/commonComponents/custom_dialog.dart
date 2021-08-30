import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomDialog extends StatelessWidget {
  final Function onYesPressed;
  final Function onClose;
  final Widget child;
  CustomDialog({@required this.onYesPressed, this.onClose, this.child});
  // LayoutBuilder(
  // builder: (BuildContext lcontext, BoxConstraints lconstraints) =>
  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(20.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          children: [
            Container(
                alignment: Alignment.centerRight,
                child: Container(
                  child: GestureDetector(
                      onTap: () => Get.back(), child: Icon(Icons.close)),
                )),
            child,
          ],
        ),
      ),
    );
  }
}

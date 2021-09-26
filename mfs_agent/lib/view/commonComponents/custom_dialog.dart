import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
            child: SingleChildScrollView(
                physics: ScrollPhysics(),
                child: Container(
                    child: Padding(
                  padding: padding,
                  child: child,
                ))),
          ),
        ],
      ),
    );
  }
}

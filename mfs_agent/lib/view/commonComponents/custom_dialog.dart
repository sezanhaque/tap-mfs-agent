import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppDialog extends StatelessWidget {
  final Function onClose;
  final Widget child;
  final EdgeInsets padding;
  AppDialog(
      {this.onClose, this.child, this.padding = const EdgeInsets.all(10)});
  // LayoutBuilder(
  // builder: (BuildContext lcontext, BoxConstraints lconstraints) =>
  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(20.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Stack(
        children: [
          Positioned(
            right: 8,
            top: 8,
            child: Container(
                // alignment: Alignment.topRight,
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
          ),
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

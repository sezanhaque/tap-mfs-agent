import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class CustomRadio<T> extends StatelessWidget {
  final T value;
  final T groupValue;
  final ValueChanged<T> onChanged;
  final double width;
  final double height;

  CustomRadio(
      {this.value,
      this.groupValue,
      this.onChanged,
      this.width = 16,
      this.height = 16});

  @override
  Widget build(BuildContext context) {
    return Container(
      // padding: const EdgeInsets.all(8.0),
      child: GestureDetector(
        onTap: () {
          onChanged(this.value);
        },
        child: Container(
          height: this.height,
          width: this.width,
          decoration: BoxDecoration(
            color: Colors.green,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Container(
              height: value == groupValue ? 6 : 12,
              width: value == groupValue ? 6 : 12,
              decoration: ShapeDecoration(
                shape: CircleBorder(),
                color: Colors.white,
                // gradient: LinearGradient(
                //   colors: value == groupValue
                //       ? [
                //           Color(0xFFE13684),
                //           Color(0xFFFF6EEC),
                //         ]
                //       : [
                //           Colors.pink,
                //           Colors.red,
                //         ],
                // ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

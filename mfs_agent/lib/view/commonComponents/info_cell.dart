import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/colors_utils.dart';

Widget InfoCell({String title, String text}) {
  return Expanded(
    child: Container(
      padding: EdgeInsets.symmetric(vertical: 10),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
          // color: Colors.pink,
          border: Border(bottom: BorderSide(color: SubTextColor, width: .2))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(color: SubTextColor),
          ),
          Text(text)
        ],
      ),
    ),
  );
}

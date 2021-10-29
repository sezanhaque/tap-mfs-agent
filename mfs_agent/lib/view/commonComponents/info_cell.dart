import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import "package:get/get_utils/src/extensions/internacionalization.dart";
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/custom_snackbar.dart';

Widget InfoCell({String title, String text, enableCopy = false}) {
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
          GestureDetector(
            onTap: enableCopy
                ? () {
                    Clipboard.setData(ClipboardData(text: text));
                    showSnackBar(
                        message: 'transaction_id_copied'.tr,
                        type: ResponseMessageType.Success.index.toString());
                  }
                : null,
            child: Row(
              children: [
                Flexible(child: Text(text)),
                enableCopy
                    ? Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: SvgPicture.asset(
                          ImageConstants.COPY,
                          height: 12,
                        ),
                      )
                    : SizedBox.shrink()
              ],
            ),
          )
        ],
      ),
    ),
  );
}

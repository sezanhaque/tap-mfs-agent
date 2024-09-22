import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import "package:get/get_utils/src/extensions/internacionalization.dart";

Widget InfoCell({required String title, required String text, enableCopy = false}) {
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
                        type: SnackbarType.Success.index);
                  }
                : null,
            child: Row(
              children: [
                // before it was like this
                // Flexible(
                //   child: Text(text),
                // ),

                // now we added horizontal scroll view
                Flexible(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Text(text),
                  ),
                ),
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

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/commonComponents/title_text.dart';
import 'package:qr_flutter/qr_flutter.dart';

class QrCodeScreen extends StatelessWidget {
  final String businessName;
  final String phoneNumber;

  const QrCodeScreen(this.businessName, this.phoneNumber, {Key key})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: Scaffold(
        body: Container(
          child: Padding(
            padding: EdgeInsets.only(
              left: AppLeftPadding,
              right: AppRightPadding,
              top: 20,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomIconButton(
                  icon: Icons.arrow_back,
                  color: PrimaryColor,
                  onPressed: () {
                    Get.back();
                  },
                ),
                SizedBox(
                  height: 30,
                ),
                Center(
                  child: Container(
                    height: getProportionateScreenHeight(40),
                    width: getProportionateScreenHeight(40),
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage(ImageConstants.qrcode),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 30,
                ),
                Center(
                  child: TitleText(
                    text: businessName,
                    fontSize: 22,
                  ),
                ),
                Center(
                  child: TitleText(
                    text: phoneNumber,
                    fontSize: 16,
                    color: SubTextColor,
                  ),
                ),
                SizedBox(
                  height: 60,
                ),
                Center(
                  child: QrImage(
                    data: phoneNumber,
                    version: QrVersions.auto,
                    size: getProportionateScreenHeight(250),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

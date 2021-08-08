import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/screens/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/screens/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/shadowed_text_field.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/view/screens/commonComponents/title_text.dart';

class QrCode extends StatelessWidget {
  const QrCode({Key key}) : super(key: key);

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
                          fit: BoxFit.contain),
                    ),
                  ),
                ),
                SizedBox(
                  height: 30,
                ),
                Center(
                  child: TitleText(
                    text: 'মায়ের দোয়া টেলিকম',
                    fontSize: 22,
                  ),
                ),
                Center(
                  child: TitleText(
                    text: '01874398934',
                    fontSize: 16,
                    color: SubTextColor,
                  ),
                ),
                SizedBox(
                  height: 60,
                ),
                Center(
                  child: Container(
                    height: SizeConfig.screenWidth - 140,
                    width: SizeConfig.screenWidth - 140,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                          image: AssetImage(ImageConstants.scan_qr),
                          fit: BoxFit.contain),
                    ),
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

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/trns_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/dimensions.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/custom_app_bar.dart';
import 'package:mfs_agent/view/commonComponents/custom_dialog.dart';
import 'package:mfs_agent/view/commonComponents/custom_snackbar.dart';
import 'package:mfs_agent/view/screens/transactions/trns_helper.dart';

class TrnsB2bTypesScreen extends StatelessWidget {
  Widget TypeCell(imagePath, text) {
    return Container(
      height: 50,
      padding: EdgeInsets.symmetric(horizontal: 13),
      decoration: BoxDecoration(
          color: Green100,
          border: Border.all(width: 1, color: Green500),
          borderRadius: BorderRadiusMedium),
      child: Row(
        children: [
          SvgPicture.asset(
            imagePath,
            fit: BoxFit.contain,
            // height: 30,
            // width: 30,
          ),
          SpaceHorizontalSmall(),
          Text(text),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return SafeArea(
      child: GetBuilder<TrnsController>(
        initState: (_) {},
        builder: (controller) {
          return Scaffold(
            appBar: CustomAppBar(
              title: 'b2b'.tr,
            ),
            //bottomNavigationBar: BottomNavBar(),
            body: Container(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.only(
                      left: AppLeftPadding, right: AppRightPadding, top: 30),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        child:
                            TypeCell(ImageConstants.WALLET, 'request_cash'.tr),
                        onTap: () => showMessageDialog(
                            isError: false,
                            bodyContent: Column(
                              children: [
                                Text('not_available'.tr,
                                    style: RichTextNormaStyle),
                                Text('coming_soon'.tr, style: RichTextBoldStyle)
                              ],
                            ),
                            footerContent: Text(
                              'back'.tr,
                              style: TextStyle(
                                  fontSize: Dimensions.FONT_SIZE_LARGE,
                                  color: BtnTextColor),
                            ),
                            footerBgColor: PrimaryColor,
                            bodyIcon: "assets/icons/ic_coming_soon.svg",
                            footerWidgetOnTap: () {
                              Get.back();
                            }),
                        // onTap: () => showCustomSnackBar('Coming Soon'),
                      ),
                      SpaceVerticalMedium(),
                      InkWell(
                        child: TypeCell(
                            ImageConstants.WALLET, 'request_emoney'.tr),
                        onTap: () => showMessageDialog(
                            isError: false,
                            bodyContent: Column(
                              children: [
                                Text('not_available'.tr,
                                    style: RichTextNormaStyle),
                                Text('coming_soon'.tr, style: RichTextBoldStyle)
                              ],
                            ),
                            footerContent: Text(
                              'back'.tr,
                              style: TextStyle(
                                  fontSize: Dimensions.FONT_SIZE_LARGE,
                                  color: BtnTextColor),
                            ),
                            footerBgColor: PrimaryColor,
                            bodyIcon: "assets/icons/ic_coming_soon.svg",
                            footerWidgetOnTap: () {
                              Get.back();
                            }),
                        // onTap: () => showCustomSnackBar('Coming Soon'),
                      ),
                      SpaceVerticalMedium(),
                      InkWell(
                        child: TypeCell(ImageConstants.WALLET, 'refund'.tr),
                        onTap: () => Get.toNamed(
                            RouteHelper.getTrnsAmountInputScreen(
                                TrnsType.B2BREFUND.index)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

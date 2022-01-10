import 'package:agentapp/controller/trns_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/header_underlined.dart';
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class REBPrepaidScreen extends StatelessWidget {
  // REBPrepaidScreen({Key key}) : super(key: key);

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

  Widget PendingBills(TrnsController controller) {
    return Container(
      padding: EdgeInsets.only(left: 18, right: 18, top: 12, bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(width: 1, color: Color(0xFFC2C2C2)),
        borderRadius: BorderRadiusMedium,
        boxShadow: [ShadowMedium],
      ),
      child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            /// Details
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${'meter_number'.tr}: ${controller.customerNumberController.text}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
                ),
                SpaceVerticalSmall(),
                Text(
                  "${'transaction_id'.tr}: 123456789",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                Text(
                  "${'date'.tr}: 10 Aug 2021",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
              ],
            ),

            /// Button
            Container(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ElevatedButton(
                    child: Text(
                      'try_again'.tr.toUpperCase(),
                      style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                    ),
                    onPressed: () {
                      print("Container clicked");
                    },
                    style: ButtonStyle(
                      backgroundColor: MaterialStateColor.resolveWith(
                          (states) => PrimaryColor),
                      shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadiusSmall,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return SafeArea(
      child: GetBuilder<TrnsController>(
        initState: (_) async {
          TrnsController controller = Get.find<TrnsController>();
          // controller.isLoading = false;
        },
        builder: (controller) {
          return Scaffold(
            appBar: CustomAppBar(
              title: 'REBPrepaid'.tr,
            ),
            //bottomNavigationBar: BottomNavBar(),
            body: Container(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.only(
                      left: AppLeftPadding, right: AppRightPadding, top: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'select_your_option'.tr,
                        style: TextStyle(
                            fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE),
                      ),
                      SpaceVerticalMedium(),
                      InkWell(
                        child: TypeCell(ImageConstants.NEW_BILL, 'new_bill'.tr),
                        onTap: () {
                          Get.toNamed(RouteHelper.getTrnsAmountInputScreen(
                              int.parse(Get.parameters['trnsType'])));
                        },
                      ),
                      SpaceVerticalMedium(),
                      HeaderUnderlined(
                          title: "pending_bills".tr,
                          textColor: COLOR_INPUT_TEXT),
                      SpaceVerticalMedium(),
                      Text(
                        'no_recent_pending_bills'.tr,
                        style:
                            TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
                      ),
                      SpaceVerticalMedium(),
                      PendingBills(controller),
                      SpaceVerticalMedium(),
                      PendingBills(controller),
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

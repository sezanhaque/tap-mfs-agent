import 'package:agentapp/controller/trns_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class TrnsWaadaaInsureScreen extends StatelessWidget {
  TrnsWaadaaInsureScreen({super.key});
  // Read once at route creation: Get.parameters is global and gets overwritten by later navigation.
  final int trnsType = int.parse(Get.parameters['trnsType']!);

  Widget TypeCell(String imagePath, String text) {
    return Container(
      height: 50,
      padding: EdgeInsets.symmetric(horizontal: 13),
      decoration: BoxDecoration(
        color: Green100,
        border: Border.all(width: 1, color: Green500),
        borderRadius: BorderRadiusMedium,
      ),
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
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<TrnsController>(
        initState: (_) {
          TrnsController controller = Get.find<TrnsController>();
          controller.resetValues();
          controller.isLoading = false;
        },
        builder: (controller) {
          return Scaffold(
            appBar: CustomAppBar(
              title: getTrnsAppBarTitle(
                transactionType: trnsType,
                overWriteTitle: controller.companyAppBarTitle(),
              ),
            ),
            body: controller.isLoading
                ? Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: AppLeftPadding,
                        right: AppRightPadding,
                        top: 30,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            child: TypeCell(
                              ImageConstants.WALLET,
                              'health_life'.tr,
                            ),
                            onTap: () => Get.toNamed(
                              RouteHelper.getWaadaaInsureWebViewScreen(
                                trnsType,
                                AppConstants
                                    .WADA_INSURANCE["HEALTH_AND_LIFE_URL"],
                              ),
                            ),
                            // onTap: () => showCustomSnackBar('Coming Soon'),
                          ),
                          SpaceVerticalMedium(),
                          InkWell(
                            child: TypeCell(
                              ImageConstants.WALLET,
                              'policy_claim'.tr,
                            ),
                            onTap: () => Get.toNamed(
                              RouteHelper.getWaadaaInsureWebViewScreen(
                                trnsType,
                                AppConstants.WADA_INSURANCE["POLICY_CLAIM_URL"],
                              ),
                            ),
                            // onTap: () => showCustomSnackBar('Coming Soon'),
                          ),
                          SpaceVerticalMedium(),
                          InkWell(
                            child: TypeCell(
                              ImageConstants.WALLET,
                              'track_your_claim'.tr,
                            ),
                            onTap: () => Get.toNamed(
                              RouteHelper.getWaadaaInsureWebViewScreen(
                                trnsType,
                                AppConstants.WADA_INSURANCE["TRACK_CLAIM"],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

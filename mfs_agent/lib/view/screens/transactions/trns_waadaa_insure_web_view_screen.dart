import 'package:agentapp/controller/trns_controller.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/custom_web_viewx.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TrnsWaadaaInsureScreenWebView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    // TODO: implement build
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
                    transactionType: int.parse(Get.parameters['trnsType']),
                    overWriteTitle: controller.companyAppBarTitle())),
            body: controller.isLoading
                ? Container(
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  )
                : Container(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: AppLeftPadding,
                        right: AppRightPadding,
                        top: 10,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // CustomWebView(url: Get.parameters['url']),
                          CustomWebViewX(url: Get.parameters['url']),
                          SpaceVerticalSmall(),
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

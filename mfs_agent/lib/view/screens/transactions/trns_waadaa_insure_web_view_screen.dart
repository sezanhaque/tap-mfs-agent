import 'package:agentapp/controller/trns_controller.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/custom_web_view.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TrnsWaadaaInsureScreenWebView extends StatelessWidget {
  TrnsWaadaaInsureScreenWebView({super.key});
  // Read once at route creation: Get.parameters is global and gets overwritten by later navigation.
  final int trnsType = int.parse(Get.parameters['trnsType']!);
  final String? url = Get.parameters['url'];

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
                : Padding(
                    padding: EdgeInsets.only(
                      left: AppLeftPadding,
                      right: AppRightPadding,
                      top: 10,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomWebView(url: url),
                        SpaceVerticalSmall(),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }
}

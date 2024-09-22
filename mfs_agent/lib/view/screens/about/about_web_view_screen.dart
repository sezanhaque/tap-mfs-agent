import 'package:agentapp/controller/about_controller.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/custom_web_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AboutWebView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
        child: GetBuilder<AboutController>(
      initState: (_) {},
      builder: (controller) {
        return Scaffold(
            appBar: CustomAppBar(title: controller.title),
            body: Container(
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
                    CustomWebView(url: controller.webViewUrl),
                    SpaceVerticalSmall(),
                  ],
                ),
              ),
            ));
      },
    ));
  }
}

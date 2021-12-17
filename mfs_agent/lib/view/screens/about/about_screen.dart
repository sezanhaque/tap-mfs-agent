import 'package:agentapp/controller/about_controller.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/view/commonComponents/bottom_widget.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/custom_text_field.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';

class AboutScreen extends StatefulWidget {
  @override
  _AboutScreenState createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'text_side_menu_about'.tr,
        actionButtons: [],
      ),
      body: SafeArea(
        child: GetBuilder<AboutController>(builder: (aboutController) {
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  CustomTextField(
                    hintText: "text_side_menu_about".tr,
                    maxLines: 5,
                    onChanged: (value) {},
                  ),
                  SpaceVerticalLarge(),
                ],
              ),
            ),
          );
        }),
      ),
      bottomNavigationBar: BottomWidget(
        children: [
          Padding(
            padding: EdgeInsets.only(
                bottom: SizeConfig.screenHeight * FooterTextPadding),
            child: FooterButton(
              title: 'next'.tr,
              onPress: () {},
            ),
          ),
        ],
      ),
    );
  }
}

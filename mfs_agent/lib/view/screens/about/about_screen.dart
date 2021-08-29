import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:mfs_agent/controller/about_controller.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/common_appbar.dart';
import 'package:mfs_agent/view/commonComponents/custom_text_field.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';

class AboutScreen extends StatefulWidget {
  @override
  _AboutScreenState createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(text: "text_side_menu_about".tr),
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
              title: 'next_step'.tr,
              onPress: () {},
            ),
          ),
        ],
      ),
    );
  }
}

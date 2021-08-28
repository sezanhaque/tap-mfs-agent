import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:mfs_agent/controller/about_controller.dart';
import 'package:mfs_agent/controller/pin_change_controller.dart';
import 'package:mfs_agent/controller/tap_limit_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/view/base/custom_text_field.dart';
import 'package:mfs_agent/view/screens/commonComponents/bottom_widget.dart';
import 'dart:convert';

import 'package:mfs_agent/view/screens/commonComponents/common_appbar.dart';
import 'package:mfs_agent/view/screens/commonComponents/footer_button.dart';
import 'package:path/path.dart';

class TapLimitScreen extends StatefulWidget {
  @override
  _TapLimitScreenState createState() => _TapLimitScreenState();
}

class _TapLimitScreenState extends State<TapLimitScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(text: "text_side_menu_about".tr),
      body: SafeArea(
        child: GetBuilder<TapLimitController>(builder: (tapController) {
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

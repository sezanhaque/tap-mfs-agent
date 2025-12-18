import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TrnsAddMoneyScreen extends StatelessWidget {
  const TrnsAddMoneyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'add_money'.tr,
      ),
      body: Center(
        child: Text(
          'Welcome',
          style: TextStyle(
            fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
            fontWeight: FontWeight.w600,
            color: SubTextColor,
          ),
        ),
      ),
    );
  }
}

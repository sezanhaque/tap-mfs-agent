import 'package:agentapp/controller/army_recrt_fees_controller.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

import '../../../../helper/ui_utils.dart';
import '../../../commonComponents/custom_app_bar.dart';
import '../../../commonComponents/search_bar_widget.dart';

class ArmyRecrtFeesListScreen extends StatefulWidget {
  const ArmyRecrtFeesListScreen({Key? key}) : super(key: key);

  @override
  _ArmyRecrtFeesListScreenState createState() =>
      _ArmyRecrtFeesListScreenState();
}

class _ArmyRecrtFeesListScreenState extends State<ArmyRecrtFeesListScreen> {
  final ArmyRecrtFeesController _controller = ArmyRecrtFeesController.to;
  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return SafeArea(
        child: Scaffold(
      appBar: CustomAppBar(
        title: 'Recruitment Fees',
      ),
      body: Padding(
        padding: EdgeInsets.only(
            left: AppLeftPadding,
            right: AppRightPadding,
            top: UtilityBillTopPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SearchBarWidget(
              headerText: "recruitment".tr,
              textEditingController: _controller.searchController,
              hintText: "search_institution_name".tr,
              onChange: (text) {
                // Implement search functionality here
                _controller.filterList();
              },
            )
          ],
        ),
      ),
    ));
  }
}

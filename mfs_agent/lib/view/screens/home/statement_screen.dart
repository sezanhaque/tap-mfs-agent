import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/statement_controller.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/models/statement_model.dart';
import 'package:mfs_agent/view/commonComponents/common_appbar.dart';

class StatementPage extends StatelessWidget {
  StatementPage({Key key}) : super(key: key);
  List<StatementModel> statements = [];
  bool isLoading = false;

  Widget ListTile() {
    return Container(
      child: Text(''),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: GetBuilder<StatementController>(initState: (_) async {
      StatementController controller = Get.find<StatementController>();
      isLoading = true;
      Response response = await controller.getStatement();
      if (response.statusCode == 200) {
        statements = List<StatementModel>.from(response.body['statement']
            .map(((item) => new StatementModel.fromJson(item))));
      }
      isLoading = false;
      controller.update();
    }, builder: (controller) {
      return Scaffold(
        appBar: CommonAppBar(
          text: 'statement'.tr,
          showAction: false,
          showLeading: false,
        ),
        // body: StatementTabBarFeatures(),
        body: isLoading
            ? Container(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            : SingleChildScrollView(
                child: Padding(
                    padding: EdgeInsets.only(
                        left: AppLeftPadding, right: AppRightPadding, top: 30),
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [...statements.map((item) => ListTile())]))),
      );
    }));
  }
}

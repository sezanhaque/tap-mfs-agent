import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mfs_agent/view/commonComponents/common_appbar.dart';
import 'package:mfs_agent/view/screens/home/tab_features.dart';
import 'package:get/get.dart';

class StatementPage extends StatelessWidget {
  const StatementPage({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        text: 'statement'.tr,
        showAction: false,
        showLeading: false,
      ),
      body: StatementTabBarFeatures(),
    );
  }
}

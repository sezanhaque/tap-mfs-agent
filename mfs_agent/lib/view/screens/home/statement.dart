import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mfs_agent/view/screens/commonComponents/common_appbar.dart';
import 'package:mfs_agent/view/screens/home/tab_features.dart';

class StatementPage extends StatelessWidget {
  const StatementPage({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        text: 'স্টেটমেন্ট',
        showAction: false,
        showLeading: false,
      ),
      body: StatementTabBarFeatures(),
    );
  }
}

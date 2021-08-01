import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/view/screens/commonComponents/bottom_navbar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: Scaffold(
        bottomNavigationBar: BottomNavBar(),
        body: SingleChildScrollView(
          child: Text('under_maintenance'.tr),
        ),
      ),
    );
  }
}

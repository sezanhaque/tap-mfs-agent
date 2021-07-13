import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/size_config.dart';

class TestView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Text("MFS_AGENT"),
      ),
    );
  }
}

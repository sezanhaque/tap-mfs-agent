import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/router/route_provider.dart';
import 'package:mfs_agent/screens/home/home_screen.dart';
import 'package:mfs_agent/screens/registration/info_extract.dart';
import 'package:mfs_agent/screens/registration/other_information.dart';
import 'package:mfs_agent/screens/registration/registration_start.dart';
import 'package:mfs_agent/screens/registration/shop_image.dart';
import 'package:mfs_agent/screens/registration/sign_in.dart';
import 'package:mfs_agent/screens/registration/tin_certificate.dart';
import 'package:mfs_agent/screens/registration/user_status.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MFS-Agent',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColorBrightness: Brightness.dark,
        primarySwatch: kPrimaryColor,
        scaffoldBackgroundColor: Colors.white,
        canvasColor: Colors.white,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: InfoExtract(),
      initialRoute: "/",
      onGenerateRoute: RouteProvider.generateRoute,
    );
  }
}

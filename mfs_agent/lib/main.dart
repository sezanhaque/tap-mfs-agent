import 'package:flutter/material.dart';
import 'package:mfs_agent/router/route_provider.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chakri App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
        canvasColor: Colors.white,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      //home: JobseekerDashBoard(), // WorkExperienceDetails(),
      initialRoute: "/",
      onGenerateRoute: RouteProvider.generateRoute,
    );
  }
}
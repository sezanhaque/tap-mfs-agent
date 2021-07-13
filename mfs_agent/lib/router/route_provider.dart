import 'package:flutter/material.dart';
import 'package:mfs_agent/screens/test_view.dart';

class RouteProvider {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      // case '/':
      //   return MaterialPageRoute(builder: (context) => SplashView());

      // case '/edit-profile-tag-section':
      //   Map<String, dynamic> values =
      //       settings.arguments as Map<String, dynamic>;
      //   return PageTransition(
      //       child: EditProfileTagSection(
      //           items: values['items'],
      //           section: values['section'],
      //           header: values["header"]),
      //       curve: Curves.linear,
      //       type: PageTransitionType.rightToLeft);

      // case '/test':
      //   Map<String, dynamic> values =
      //   settings.arguments as Map<String, dynamic>;
      //   return MaterialPageRoute(
      //       settings: RouteSettings(name: settings.name, arguments: values),
      //       builder: (context) => TestView(title: values['title']));
      default:
        return MaterialPageRoute(builder: (context) => TestView());
    }
  }
}

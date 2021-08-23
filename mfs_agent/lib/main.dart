import 'dart:async';

import 'package:camera/camera.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/localization_controller.dart';
import 'package:mfs_agent/controller/registration_controller.dart';
import 'package:mfs_agent/controller/theme_controller.dart';
import 'package:mfs_agent/helper/notification_helper.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/theme/dark_theme.dart';
import 'package:mfs_agent/theme/light_theme.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/util/messages.dart';
import 'package:mfs_agent/view/screens/customer_registration/customer_registration_complete_screen.dart';
import 'package:mfs_agent/view/screens/customer_registration/customer_registration_main_screen.dart';
import 'package:mfs_agent/view/screens/customer_registration/customer_registration_other_info_screen.dart';
import 'package:mfs_agent/view/screens/customer_registration/customer_registration_second_step_complete_screen.dart';
import 'package:mfs_agent/view/screens/dashboard/dashboard_screen.dart';
import 'package:mfs_agent/view/screens/home/home_screen.dart';
import 'package:url_strategy/url_strategy.dart';

import 'helper/get_di.dart' as di;

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> main() async {
  setPathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  final cameras = await availableCameras();
  await Firebase.initializeApp();
  Map<String, Map<String, String>> _languages = await di.init();

  try {
    if (GetPlatform.isMobile) {
      final NotificationAppLaunchDetails notificationAppLaunchDetails =
          await flutterLocalNotificationsPlugin
              .getNotificationAppLaunchDetails();
      if (notificationAppLaunchDetails?.didNotificationLaunchApp ?? false) {
        //_orderID = notificationAppLaunchDetails.payload != null ? int.parse(notificationAppLaunchDetails.payload) : null;
      }
      await NotificationHelper.initialize(flutterLocalNotificationsPlugin);
      FirebaseMessaging.onBackgroundMessage(myBackgroundMessageHandler);
    }
  } catch (e) {}

  runApp(MyApp(languages: _languages, cameras: cameras));
}

class MyApp extends StatelessWidget {
  final Map<String, Map<String, String>> languages;
  final List<CameraDescription> cameras;

  MyApp({@required this.languages, @required this.cameras});

  @override
  Widget build(BuildContext context) {
    Get.find<RegistrationController>().cameras = cameras;
    return GetBuilder<ThemeController>(
      builder: (themeController) {
        return GetBuilder<LocalizationController>(
          builder: (localizeController) {
            return GetMaterialApp(
              title: AppConstants.APP_NAME,
              debugShowCheckedModeBanner: false,
              navigatorKey: Get.key,
              //theme: themeController.darkTheme ? dark : light,
              locale: localizeController.locale,
              theme: ThemeData(
                primarySwatch: Colors.green,
                primaryColor: Color(0xffffffff),
              ),
              translations: Messages(languages: languages),
              fallbackLocale: Locale(AppConstants.languages[0].languageCode,
                  AppConstants.languages[0].countryCode),
              initialRoute: RouteHelper.getSignInRoute('01657836432'),
              getPages: RouteHelper.routes,
              defaultTransition: Transition.topLevel,
              transitionDuration: Duration(milliseconds: 500),
              // home: DashboardScreen(
              //   pageIndex: 0,
              // ),
            );
          },
        );
      },
    );
  }
}

import 'dart:async';

import 'package:camera/camera.dart';
import 'package:connectivity/connectivity.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/customer_onboarding_controller.dart';
import 'package:mfs_agent/controller/localization_controller.dart';
import 'package:mfs_agent/controller/registration_controller.dart';
import 'package:mfs_agent/controller/theme_controller.dart';
import 'package:mfs_agent/helper/check_internet_connectivity.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/notification_helper.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/util/messages.dart';
import 'package:mfs_agent/view/commonComponents/confirm_dialog.dart';
import 'package:mfs_agent/view/commonComponents/custom_dialog.dart';
import 'package:url_strategy/url_strategy.dart';

import 'helper/get_di.dart' as di;

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> main() async {
  setPathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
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

  final CheckInternetConnectivity _connectivity =
      CheckInternetConnectivity.instance;

  MyApp({@required this.languages, @required this.cameras});

  void checkInternet() {
    _connectivity.initialize();
    // _connectivity.connectionChange.listen((response) {
    //   print("From Main Dart response: $response)");
    //   bool isOnline = false;
    //   if (response.keys.toList()[0] == ConnectivityResult.wifi ||
    //       response.keys.toList()[0] == ConnectivityResult.mobile) {
    //     if (response.values.toList()[0] != true) {
    //       // getProcessingDialog();
    //       Get.dialog(ConfirmDialog(
    //         text: 'no_internet'.tr,
    //       ));
    //       isOnline = false;
    //     } else {
    //       isOnline = true;
    //     }
    //   } else {
    //     // getProcessingDialog();
    //     Get.dialog(ConfirmDialog(
    //       text: 'no_internet'.tr,
    //     ));
    //     isOnline = false;
    //   }
    //   print("Internet : ${isOnline ? 'Connected' : 'Not connected'}");
    // });
  }

  void getProcessingDialog() {
    Get.dialog(
        WillPopScope(
          onWillPop: () {},
          child: AppDialog(
            isDismissible: false,
            child: Center(
              child: (Column(
                children: [
                  Container(
                    height: 83,
                    width: 83,
                    decoration: BoxDecoration(
                        color: Colors.white,
                        // shape: BoxShape.circle,
                        borderRadius: BorderRadius.all(Radius.circular(100)),
                        border: Border.all(width: 4, color: PrimaryColor)),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  SpaceVerticalMedium(),
                  Text('no_internet'.tr),
                  SpaceVerticalMedium(),
                  Text('no_internet_message'.tr),
                  SpaceVerticalMedium(),
                ],
              )),
            ),
          ),
        ),
        barrierDismissible: false);
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
        statusBarColor: Colors.green,
        statusBarBrightness: Brightness.light,
        statusBarIconBrightness: Brightness.light));
    Get.find<RegistrationController>().cameras = cameras;
    Get.find<CustomerOnboardingController>().cameras = cameras;
    return GetBuilder<ThemeController>(
      builder: (themeController) {
        return GetBuilder<LocalizationController>(
          initState: (_) {
            checkInternet();
          },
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
                unselectedWidgetColor: Colors.green,
                scaffoldBackgroundColor: Colors.white,
              ),
              translations: Messages(
                languages: languages,
              ),
              fallbackLocale: Locale(
                AppConstants.languages[0].languageCode,
                AppConstants.languages[0].countryCode,
              ),
              initialRoute: RouteHelper.getSplashRoute(),
              getPages: RouteHelper.routes,
              defaultTransition: Transition.topLevel,
              transitionDuration: Duration(
                milliseconds: 500,
              ),
              //home: SignInScreen(userPhoneNumber: "01812345251"),
              //home:CustomerRegPhotoCameraScreen(),
            );
          },
        );
      },
    );
  }
}

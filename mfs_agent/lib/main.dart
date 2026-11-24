import 'dart:async';
import 'dart:convert';

import 'package:agentapp/controller/customer_onboarding_controller.dart';
import 'package:agentapp/controller/localization_controller.dart';
import 'package:agentapp/controller/registration_controller.dart';
import 'package:agentapp/controller/sign_in_controller.dart';
import 'package:agentapp/controller/theme_controller.dart';
import 'package:agentapp/firebase_options.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/messages.dart';
import 'package:camera/camera.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

import 'helper/get_di.dart' as di;
import 'presentation/gate/gate_host.dart';
import 'src/shared/helpers/agent_receipt_listener.dart';
import 'presentation/security/sensitive_screen_service.dart';
import 'models/firebase_notification_model.dart' show FirebaseNotificationModel;
import 'services/device_identifier_service.dart';
import 'services/firebase_notification_service.dart';
import 'services/telemetry.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase FIRST
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
    !kDebugMode,
  );
  FlutterError.onError = (d) =>
      FirebaseCrashlytics.instance.recordFlutterFatalError(
        d.copyWith(exception: Telemetry.scrub(d.exception)),
      );
  PlatformDispatcher.instance.onError = (e, s) {
    FirebaseCrashlytics.instance.recordError(
      Telemetry.scrub(e),
      s,
      fatal: true,
    );
    return true;
  };
  await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(!kDebugMode);
  Telemetry.analytics = FirebaseAnalytics.instance;
  Telemetry.crashlytics = FirebaseCrashlytics.instance;

  // Register background FCM handler as early as possible to avoid race conditions.
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  await FirebaseNotificationService.instance.initNotifications();

  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: Colors.green,
      statusBarBrightness: Brightness.light,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  // Camera enumeration can fail on broken OEM camera HALs; never block app start.
  List<CameraDescription> cameras = [];
  try {
    cameras = await availableCameras();
  } catch (e, s) {
    FirebaseCrashlytics.instance.recordError(Telemetry.scrub(e), s);
  }
  Map<String, Map<String, String>> languages = await di.init();
  await DeviceIdentifierService.getId();

  runApp(MyApp(languages: languages, cameras: cameras));
}

class MyApp extends StatefulWidget {
  final Map<String, Map<String, String>>? languages;
  final List<CameraDescription> cameras;

  const MyApp({super.key, required this.languages, required this.cameras});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  /// Keep track of the last known SIM state.
  String? _lastSimState;

  @override
  void initState() {
    super.initState();

    /// Handle notification if app was launched from terminated state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 5000), () async {
        final NotificationAppLaunchDetails? notificationAppLaunchDetails =
            await FirebaseNotificationService.instance.localNotifications
                .getNotificationAppLaunchDetails();

        if (notificationAppLaunchDetails?.didNotificationLaunchApp == true) {
          debugPrint(
            '🔔 Handling initial message from notification launch... ${notificationAppLaunchDetails?.notificationResponse?.payload}',
          );
          FirebaseNotificationService.instance.showNotificationDialog(
            notificationModel: FirebaseNotificationModel.fromMap(
              notificationAppLaunchDetails?.notificationResponse != null
                  ? jsonDecode(
                      notificationAppLaunchDetails!
                          .notificationResponse!
                          .payload!,
                    )
                  : const {},
              null,
            ),
          );
        }
      });
    });
  }

  /// Callback function to handle the SIM state change event.
  ///
  /// This function will be called whenever the SIM state changes.
  ///
  /// If the SIM state is ABSENT, it will unbind the user from the current session.
  ///
  /// Otherwise, it will update the last known SIM state.
  void onSimStateChange(dynamic event) {
    final currentSimState = event.data['ss'];

    // Check if the state has actually changed
    if (currentSimState == 'ABSENT' && _lastSimState != 'ABSENT') {
      // Update the last state
      _lastSimState = currentSimState;
      Get.find<SignInController>().unBindUser();
    } else if (currentSimState != 'ABSENT') {
      // Update last state if not absent
      _lastSimState = currentSimState;
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.green,
        statusBarBrightness: Brightness.light,
        statusBarIconBrightness: Brightness.light,
      ),
    );
    Get.find<RegistrationController>().cameras = widget.cameras;
    Get.find<CustomerOnboardingController>().cameras = widget.cameras;
    return GetBuilder<ThemeController>(
      builder: (themeController) {
        return GetBuilder<LocalizationController>(
          initState: (_) {},
          builder: (localizeController) {
            return GetMaterialApp(
              title: AppConstants.APP_NAME,
              debugShowCheckedModeBanner: false,
              navigatorKey: Get.key,
              navigatorObservers: [
                FirebaseAnalyticsObserver(
                  analytics: FirebaseAnalytics.instance,
                  nameExtractor: Telemetry.screenName,
                ),
                agentPageObserver,
              ],
              locale: localizeController.locale,
              theme:
                  ThemeData(
                    useMaterial3: true,
                    colorScheme: ColorScheme.fromSwatch(
                      primarySwatch: Colors.green,
                      errorColor: Colors.red,
                      accentColor: Colors.grey,
                      backgroundColor: Colors.green,
                      brightness: Brightness.light,
                    ),

                    primarySwatch: Colors.green,
                    primaryColor: Colors.green,
                    unselectedWidgetColor: Colors.green,
                    scaffoldBackgroundColor: Colors.white,
                    textSelectionTheme: TextSelectionThemeData(
                      selectionColor: Colors.green.shade200,
                      selectionHandleColor: Colors.green,
                    ),

                    // Input decoration theme for TextFields, etc.
                    inputDecorationTheme: InputDecorationTheme(
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.green),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.green),
                      ),
                      border: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.green),
                      ),
                    ),

                    // Checkbox theme
                    checkboxTheme: CheckboxThemeData(
                      fillColor: WidgetStateProperty.resolveWith<Color?>((
                        Set<WidgetState> states,
                      ) {
                        if (states.contains(WidgetState.selected)) {
                          return Colors.green; // Green when checked
                        }
                        return Colors.white; // White when unchecked
                      }),
                      checkColor: WidgetStateProperty.all(
                        Colors.white,
                      ), // Color of the check mark inside when checked
                    ),

                    // Switch theme
                    switchTheme: SwitchThemeData(
                      trackColor: WidgetStateProperty.all(Colors.green),
                      thumbColor: WidgetStateProperty.all(Colors.green),
                    ),

                    // Radio theme
                    radioTheme: RadioThemeData(
                      fillColor: WidgetStateProperty.all(Colors.green),
                    ),

                    // Customize ElevatedButton
                    elevatedButtonTheme: ElevatedButtonThemeData(
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white, // Green text
                        backgroundColor: Colors.green, // Green background
                      ),
                    ),

                    // Set global text theme with updated names
                    textTheme: TextTheme(
                      bodyLarge: TextStyle(
                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      ), // Reduced font size
                      bodyMedium: TextStyle(
                        fontSize: Dimensions.FONT_SIZE_SMALL,
                      ),
                      // labelLarge: TextStyle(color: Colors.green), // Button text color
                    ),

                    buttonTheme: ButtonThemeData(
                      buttonColor:
                          Colors.green, // Background color (orange in my case).
                      textTheme: ButtonTextTheme.accent,
                      colorScheme: Theme.of(context).colorScheme.copyWith(
                        secondary: Colors.white,
                      ), // Text color
                    ),

                    textButtonTheme: TextButtonThemeData(
                      style: ButtonStyle(
                        foregroundColor:
                            WidgetStateProperty.resolveWith<Color?>((
                              Set<WidgetState> states,
                            ) {
                              if (states.contains(WidgetState.pressed)) {
                                return Colors.green.withValues(alpha: 0.5);
                              }
                              return Colors
                                  .green; // Use the component's default.
                            }),
                        backgroundColor:
                            WidgetStateProperty.resolveWith<Color?>((
                              Set<WidgetState> states,
                            ) {
                              if (states.contains(WidgetState.pressed)) {
                                return Colors.white.withValues(alpha: 0.5);
                              }
                              return Colors
                                  .white; // Use the component's default.
                            }),
                      ),
                    ),

                    // Progress Indicator
                    progressIndicatorTheme: ProgressIndicatorThemeData(
                      color: Colors.green,
                    ),
                  ).copyWith(
                    brightness: Brightness.light,
                    buttonTheme: ButtonThemeData(
                      buttonColor:
                          Colors.green, // Background color (orange in my case).
                      textTheme: ButtonTextTheme.accent,
                      colorScheme: Theme.of(context).colorScheme.copyWith(
                        secondary: Colors.white,
                      ), // Text color
                    ),
                    colorScheme: ColorScheme.fromSwatch(
                      primarySwatch: Colors.green,
                      errorColor: Colors.red,
                      accentColor: Colors.grey,
                      backgroundColor: Colors.green,
                      brightness: Brightness.light,
                    ),
                    primaryColor: Colors.green,
                    primaryColorLight: Colors.green,
                    primaryColorDark: Colors.green,
                  ),
              translations: Messages(languages: widget.languages),
              fallbackLocale: Locale(
                AppConstants.languages[0].languageCode!,
                AppConstants.languages[0].countryCode,
              ),
              initialRoute: RouteHelper.getSplashRoute(),
              getPages: RouteHelper.routes,
              // Toggle the native sensitive-screen guard (FLAG_SECURE + overlay
              // defense) as auth/PIN routes are entered and left.
              routingCallback: (routing) => Get.find<SensitiveScreenService>()
                  .onRouteChanged(routing?.current),
              defaultTransition: Transition.topLevel,
              transitionDuration: Duration(milliseconds: 500),
              // Host the security / no-internet / VPN gates ABOVE the Navigator
              // so route changes can never remove them.
              builder: (context, child) => GateHost(
                child: AgentReceiptListener(
                  child: child ?? const SizedBox.shrink(),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

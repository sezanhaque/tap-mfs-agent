import 'dart:convert';

import 'package:connectivity/connectivity.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/about_controller.dart';
import 'package:mfs_agent/controller/auth_controller.dart';
import 'package:mfs_agent/controller/network_controller.dart';
import 'package:mfs_agent/controller/customer_onboarding_controller.dart';
import 'package:mfs_agent/controller/home_controller.dart';
import 'package:mfs_agent/controller/localization_controller.dart';
import 'package:mfs_agent/controller/notification_controller.dart';
import 'package:mfs_agent/controller/order_controller.dart';
import 'package:mfs_agent/controller/pin_change_controller.dart';
import 'package:mfs_agent/controller/registration_controller.dart';
import 'package:mfs_agent/controller/sign_in_controller.dart';
import 'package:mfs_agent/controller/splash_controller.dart';
import 'package:mfs_agent/controller/statement_controller.dart';
import 'package:mfs_agent/controller/tap_limit_controller.dart';
import 'package:mfs_agent/controller/theme_controller.dart';
import 'package:mfs_agent/controller/trns_controller.dart';
import 'package:mfs_agent/controller/user_status_controller.dart';
import 'package:mfs_agent/data/api/api_client.dart';
import 'package:mfs_agent/data/model/response/language_model.dart';
import 'package:mfs_agent/data/repository/auth_repo.dart';
import 'package:mfs_agent/data/repository/customer_onboarding_repo.dart';
import 'package:mfs_agent/data/repository/home_repo.dart';
import 'package:mfs_agent/data/repository/language_repo.dart';
import 'package:mfs_agent/data/repository/menu_repo.dart';
import 'package:mfs_agent/data/repository/notification_repo.dart';
import 'package:mfs_agent/data/repository/order_repo.dart';
import 'package:mfs_agent/data/repository/registration_repo.dart';
import 'package:mfs_agent/data/repository/sign_in_repo.dart';
import 'package:mfs_agent/data/repository/splash_repo.dart';
import 'package:mfs_agent/data/repository/statement_repo.dart';
import 'package:mfs_agent/data/repository/trns_repo.dart';
import 'package:mfs_agent/data/repository/user_status_repo.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Map<String, Map<String, String>>> init() async {
  // Core
  final sharedPreferences = await SharedPreferences.getInstance();
  Get.lazyPut(() => sharedPreferences);
  Get.lazyPut(() => ApiClient(
      appBaseUrl: AppConstants.BASE_URL, sharedPreferences: Get.find()));

  // Repository
  Get.lazyPut(
      () => SplashRepo(sharedPreferences: Get.find(), apiClient: Get.find()));
  Get.lazyPut(() =>
      UserStatusRepo(sharedPreferences: Get.find(), apiClient: Get.find()));
  Get.lazyPut(
      () => SignInRepo(sharedPreferences: Get.find(), apiClient: Get.find()));
  Get.lazyPut(() =>
      RegistrationRepo(sharedPreferences: Get.find(), apiClient: Get.find()));
  Get.lazyPut(
      () => HomeRepo(sharedPreferences: Get.find(), apiClient: Get.find()));

  Get.lazyPut(() => LanguageRepo());
  Get.lazyPut(
      () => AuthRepo(apiClient: Get.find(), sharedPreferences: Get.find()));
  Get.lazyPut(() =>
      NotificationRepo(apiClient: Get.find(), sharedPreferences: Get.find()));
  Get.lazyPut(
      () => OrderRepo(apiClient: Get.find(), sharedPreferences: Get.find()));
  Get.lazyPut(
      () => TrnsRepo(sharedPreferences: Get.find(), apiClient: Get.find()));
  Get.lazyPut(() =>
      StatementRepo(sharedPreferences: Get.find(), apiClient: Get.find()));

  Get.lazyPut(
      () => MenuRepo(sharedPreferences: Get.find(), apiClient: Get.find()));
  Get.lazyPut(() => CustomerOnboardingRepo(
      sharedPreferences: Get.find(), apiClient: Get.find()));

  // Controller
  Get.lazyPut(() => ThemeController(sharedPreferences: Get.find()));
  Get.lazyPut(() => SplashController(splashRepo: Get.find()));
  Get.lazyPut(() => UserStatusController(userStatusRepo: Get.find()));
  Get.lazyPut(() => SignInController(
        signInRepo: Get.find(),
        sharedPreferences: Get.find(),
      ));
  Get.lazyPut(() => RegistrationController(regRepo: Get.find()));
  Get.lazyPut(() => HomeController(homeRepo: Get.find()));

  Get.lazyPut(() => LocalizationController(sharedPreferences: Get.find()));
  Get.lazyPut(() => AuthController(authRepo: Get.find()));
  Get.lazyPut(() => NotificationController(notificationRepo: Get.find()));
  Get.lazyPut(() => OrderController(orderRepo: Get.find()));
  Get.lazyPut(() => TrnsController(trnsRepo: Get.find()));
  Get.lazyPut(() => StatementController(statementRepo: Get.find()));

  Get.lazyPut(() => PinChangeController(
        sharedPreferences: Get.find(),
        menuRepo: Get.find(),
      ));
  Get.lazyPut(() => AboutController(sharedPreferences: Get.find()));
  Get.lazyPut(() => TapLimitController(sharedPreferences: Get.find()));
  Get.lazyPut(() => CustomerOnboardingController(
        repository: Get.find(),
        sharedPreferences: Get.find(),
      ));
  Get.lazyPut(() => InternetController(
      connectivity: new Connectivity(), sharedPreferences: Get.find()));

  // Retrieving localized data
  Map<String, Map<String, String>> _languages = Map();

  for (LanguageModel languageModel in AppConstants.languages) {
    String jsonStringValues = await rootBundle
        .loadString('assets/language/${languageModel.languageCode}.json');
    Map<String, dynamic> _mappedJson = json.decode(jsonStringValues);
    Map<String, String> _json = Map();
    _mappedJson.forEach((key, value) {
      _json[key] = value.toString();
    });
    _languages['${languageModel.languageCode}_${languageModel.countryCode}'] =
        _json;
  }
  return _languages;
}

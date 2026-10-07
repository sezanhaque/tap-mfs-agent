import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/data/api/services/app_config_api_service.dart';
import 'package:agentapp/models/force_update/force_update_config_response.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/device_identifier_service.dart';
// import 'package:uuid/uuid.dart';

class SplashRepo {
  final deviceInfoPlugin = DeviceInfoPlugin();
  ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  final AppConfigApiService appConfigApiService;
  // final uuid = Uuid();

  SplashRepo({
    required this.sharedPreferences,
    required this.apiClient,
    required this.appConfigApiService,
  });

  Future<Response> getConfigData() async {
    return await apiClient.getData(AppConstants.CONFIG_URI);
  }

  /// Force update / maintenance config. Throws [DioException] on failure; the
  /// caller decides how to degrade.
  Future<ForceUpdateConfigResponse> getForceUpdateConfig() {
    return appConfigApiService.getForceUpdateConfig();
  }

  String? getUserMobileNumber() {
    return sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);
  }

  bool shouldGoToLoginScreen() {
    // sharedPreferences.clear();
    bool isFirstRegDone =
        sharedPreferences.getBool(AppConstants.FIRST_REG_DONE) ?? false;
    return isFirstRegDone ||
        sharedPreferences.containsKey(AppConstants.USER_MOBILE_NUMBER);
  }

  void clearRegDone() {
    sharedPreferences.setBool(AppConstants.FIRST_REG_DONE, false);
  }

  Future<bool> initSharedData() async {
    if (!sharedPreferences.containsKey(AppConstants.DEVICE_ID)) {
      return await DeviceIdentifierService.getId().then((deviceId) {
        if (deviceId.isNotEmpty) {
          return true;
        }
        return false;
      });
    }
    if (!sharedPreferences.containsKey(AppConstants.THEME)) {
      return sharedPreferences.setBool(AppConstants.THEME, false);
    }
    if (!sharedPreferences.containsKey(AppConstants.COUNTRY_CODE)) {
      return sharedPreferences.setString(
        AppConstants.COUNTRY_CODE,
        AppConstants.languages[0].countryCode!,
      );
    }
    if (!sharedPreferences.containsKey(AppConstants.LANGUAGE_CODE)) {
      return sharedPreferences.setString(
        AppConstants.LANGUAGE_CODE,
        AppConstants.languages[0].languageCode!,
      );
    }
    if (!sharedPreferences.containsKey(AppConstants.NOTIFICATION)) {
      return sharedPreferences.setBool(AppConstants.NOTIFICATION, true);
    }
    if (!sharedPreferences.containsKey(AppConstants.INTRO)) {
      return sharedPreferences.setBool(AppConstants.INTRO, true);
    }
    return Future.value(true);
  }

  bool showIntro() {
    return sharedPreferences.getBool(AppConstants.INTRO) ?? true;
  }

  void setIntro(bool intro) {
    sharedPreferences.setBool(AppConstants.INTRO, intro);
  }

  Future<bool> removeSharedData() {
    Future<bool> result = sharedPreferences.clear();

    DeviceIdentifierService.getId().then((deviceId) {
      debugPrint('Device ID after clearing shared data: $deviceId');
    });

    return result;
  }
}

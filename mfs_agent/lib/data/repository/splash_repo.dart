import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
// import 'package:uuid/uuid.dart';

class SplashRepo {
  final deviceInfoPlugin = DeviceInfoPlugin();
  ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  // final uuid = Uuid();

  SplashRepo({@required this.sharedPreferences, @required this.apiClient});

  Future<Response> getConfigData() async {
    Response _response = await apiClient.getData(AppConstants.CONFIG_URI);
    return _response;
  }

  String getUserMobileNumber() {
    return sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);
  }

  bool shouldGoToLoginScreen() {
    // sharedPreferences.clear();
    sharedPreferences.remove(AppConstants.USER_MOBILE_NUMBER);
    sharedPreferences.remove(AppConstants.TOKEN);
    bool isFirstRegDone =
        sharedPreferences.getBool(AppConstants.FIRST_REG_DONE) ?? false;
    return isFirstRegDone ||
        sharedPreferences.containsKey(AppConstants.USER_MOBILE_NUMBER);
  }

  void clearRegDone() {
    sharedPreferences.setBool(AppConstants.FIRST_REG_DONE, false);
  }

  Future<bool> initSharedData() {
    if (!sharedPreferences.containsKey(AppConstants.DEVICE_ID)) {
      return setDeviceID();
    }
    if (!sharedPreferences.containsKey(AppConstants.THEME)) {
      return sharedPreferences.setBool(AppConstants.THEME, false);
    }
    if (!sharedPreferences.containsKey(AppConstants.COUNTRY_CODE)) {
      return sharedPreferences.setString(
          AppConstants.COUNTRY_CODE, AppConstants.languages[0].countryCode);
    }
    if (!sharedPreferences.containsKey(AppConstants.LANGUAGE_CODE)) {
      return sharedPreferences.setString(
          AppConstants.LANGUAGE_CODE, AppConstants.languages[0].languageCode);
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
    return sharedPreferences.clear();
  }

  Future<bool> setDeviceID() async {
    final deviceID = (await deviceInfoPlugin.androidInfo).androidId;
    return sharedPreferences.setString(AppConstants.DEVICE_ID, deviceID);
  }
}

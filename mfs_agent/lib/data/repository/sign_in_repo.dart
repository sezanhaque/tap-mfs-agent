import 'dart:async';
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:mfs_agent/data/api/api_client.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignInRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  SignInRepo({@required this.apiClient, @required this.sharedPreferences});

  Future<Response> checkUserStatus(String phoneNumber) async {
    return await apiClient.getData(
      AppConstants.REG_USER_PRESENCE_CHECK_URI + phoneNumber,
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
    );
  }

  Future<Response> login(String phoneNumber, String pin) async {
    return await apiClient.postData(
      AppConstants.LOGIN_URI,
      {
        "msisdn": phoneNumber,
        "pin": base64.encode(utf8.encode(pin)),
      },
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
      },
    );
  }

  Future<bool> saveUserToken(String token) async {
    apiClient.token = token;
    apiClient.mainHeaders = {
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token'
    };
    return await sharedPreferences.setString(AppConstants.TOKEN, token);
  }

  String getUserToken() {
    return sharedPreferences.getString(AppConstants.TOKEN) ?? "";
  }

  bool isLoggedIn() {
    return sharedPreferences.containsKey(AppConstants.TOKEN);
  }

  Future<bool> clearSharedData() async {
    if (!GetPlatform.isWeb) {
      await FirebaseMessaging.instance.unsubscribeFromTopic(AppConstants.TOPIC);
    }
    await sharedPreferences.remove(AppConstants.TOKEN);
    return true;
  }
}

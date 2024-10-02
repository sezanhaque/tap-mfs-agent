import 'dart:async';

import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/util/app_constants.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserStatusRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  UserStatusRepo({@required this.apiClient, @required this.sharedPreferences});

  Future<Response> checkUserStatus(String phoneNumber) async {
    // print("Device ID: ${sharedPreferences.getString(AppConstants.DEVICE_ID)}");
    return await apiClient
        .postData(AppConstants.REG_USER_PRESENCE_CHECK_URI_V2 + phoneNumber, {
      'msisdn': phoneNumber,
    }, headers: {
      // 'deviceId': "device1",
      'deviceId': sharedPreferences.getString(AppConstants.DEVICE_ID),
    });
  }

  Future<Response> generateOtp(String deviceType, String phoneNumber) async {
    return await apiClient.postData(AppConstants.GENERATE_OTP_URI, {
      "serviceName": AppConstants.REGISTRATION_SERVICE_NAME,
      "deviceType": deviceType,
      "receiverInfo": phoneNumber,
    });
  }

  Future<Response> deviceValidateOtp(String otp, String otpReferenceId,
      String phoneNumber, String serviceName) async {
    return await apiClient.postData(AppConstants.DEVICE_VALIDATE_OTP_URI, {
      "otp": otp,
      "otpReferenceId": otpReferenceId,
      // "deviceId": 'device1',
      "deviceId": sharedPreferences.getString(AppConstants.DEVICE_ID),
      "walletNumber": "88" + phoneNumber,
      "serviceName": serviceName,
    });
  }

  Future<bool> saveUserToken(String token) async {
    return await sharedPreferences.setString(AppConstants.TOKEN, token);
  }

  // Future<Response> validateOtp(
  //     String otp, String otpReferenceId, String phoneNumber) async {
  //   return await apiClient.postData(AppConstants.VALIDATE_OTP_URI, {
  //     "otp": otp,
  //     "otpReferenceId": otpReferenceId,
  //     "receiverInfo": phoneNumber
  //   });
  // }

  Future<Response> updateToken() async {
    String _deviceToken;
    if (GetPlatform.isIOS) {
      // NotificationSettings settings =
      //     await FirebaseMessaging.instance.requestPermission(
      //   alert: true,
      //   announcement: false,
      //   badge: true,
      //   carPlay: false,
      //   criticalAlert: false,
      //   provisional: false,
      //   sound: true,
      // );
      // if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      //   _deviceToken = await _saveDeviceToken();
      // }
    } else {
      _deviceToken = await _saveDeviceToken();
    }
    if (!GetPlatform.isWeb) {
      // FirebaseMessaging.instance.subscribeToTopic(AppConstants.TOPIC);
    }
    return await apiClient.postData(AppConstants.TOKEN_URI,
        {"_method": "put", "token": getUserToken(), "fcm_token": _deviceToken});
  }

  Future<String> _saveDeviceToken() async {
    String _deviceToken = '';
    // if (!GetPlatform.isWeb) {
    //   _deviceToken = await FirebaseMessaging.instance.getToken();
    // }
    if (_deviceToken != null) {
      print('--------Device Token---------- ' + _deviceToken);
    }
    return _deviceToken;
  }

  Future<Response> verifyToken(String phone, String token) async {
    return await apiClient.postData(
        AppConstants.VERIFY_TOKEN_URI, {"phone": phone, "reset_token": token});
  }

  String getUserToken() {
    return sharedPreferences.getString(AppConstants.TOKEN) ?? "";
  }

  String getUserMobile() {
    return sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER) ?? "";
  }

  Future<bool> saveUserMobileNumber(String mobileNumber) async {
    return await sharedPreferences.setString(
        AppConstants.USER_MOBILE_NUMBER, mobileNumber);
  }

  Future<bool> saveUserMno(String mno) async {
    return await sharedPreferences.setString(AppConstants.USER_MNO, mno);
  }

  Future<Response> logoutUser() async {
    return await apiClient.postData(AppConstants.SIGN_OUT, {
      "phone": sharedPreferences.getString(AppConstants.USER_MNO),
      "reset_token": getUserToken()
    });
  }

  String getUserName() {
    return sharedPreferences.getString(AppConstants.AGENT_USER_NAME) ?? "";
  }
}

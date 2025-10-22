import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/data/model/response/profile_model.dart';
import 'package:agentapp/util/app_constants.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  AuthRepo({required this.apiClient, required this.sharedPreferences});

  Future<Response> login(String email, String password) async {
    return await apiClient.postData(AppConstants.LOGIN_URI, {
      "email": email,
      "password": password,
    });
  }

  Future<Response> getProfileInfo() async {
    return await apiClient.getData(AppConstants.PROFILE_URI + getUserToken());
  }

  Future<http.StreamedResponse> updateProfile(
    ProfileModel userInfoModel,
    XFile? data,
    String token,
  ) async {
    http.MultipartRequest request = http.MultipartRequest(
      'POST',
      Uri.parse('${AppConstants.BASE_URL}${AppConstants.UPDATE_PROFILE_URI}'),
    );
    request.headers.addAll(<String, String>{'Authorization': 'Bearer $token'});
    if (GetPlatform.isMobile && data != null) {
      File file = File(data.path);
      request.files.add(
        http.MultipartFile(
          'image',
          file.readAsBytes().asStream(),
          file.lengthSync(),
          filename: file.path.split('/').last,
        ),
      );
    } else if (GetPlatform.isWeb && data != null) {
      Uint8List list = await data.readAsBytes();
      var part = http.MultipartFile(
        'image',
        data.readAsBytes().asStream(),
        list.length,
        filename: basename(data.path),
        contentType: MediaType('image', 'jpg'),
      );
      request.files.add(part);
    }
    Map<String, String> fields = {};
    fields.addAll(<String, String>{
      '_method': 'put',
      'f_name': userInfoModel.fName!,
      'l_name': userInfoModel.lName!,
      'email': userInfoModel.email!,
      'token': getUserToken(),
    });
    request.fields.addAll(fields);
    http.StreamedResponse response = await request.send();
    return response;
  }

  Future<Response> changePassword(
    ProfileModel userInfoModel,
    String password,
  ) async {
    return await apiClient.postData(AppConstants.UPDATE_PROFILE_URI, {
      '_method': 'put',
      'f_name': userInfoModel.fName,
      'l_name': userInfoModel.lName,
      'email': userInfoModel.email,
      'password': password,
      'token': getUserToken(),
    });
  }

  Future<Response> updateToken() async {
    String? deviceToken;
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
      deviceToken = await _saveDeviceToken();
    }
    if (!GetPlatform.isWeb) {
      // FirebaseMessaging.instance.subscribeToTopic(AppConstants.TOPIC);
    }
    return await apiClient.postData(AppConstants.TOKEN_URI, {
      "_method": "put",
      "token": getUserToken(),
      "fcm_token": deviceToken,
    });
  }

  Future<String?> _saveDeviceToken() async {
    String? deviceToken = '';
    if (!GetPlatform.isWeb) {
      // _deviceToken = (await FirebaseMessaging.instance.getToken())!;
    }
    print('--------Device Token---------- $deviceToken');
    return deviceToken;
  }

  Future<Response> forgetPassword(String phone) async {
    return await apiClient.postData(AppConstants.FORGET_PASSWORD_URI, {
      "phone": phone,
    });
  }

  Future<Response> verifyToken(String phone, String token) async {
    return await apiClient.postData(AppConstants.VERIFY_TOKEN_URI, {
      "phone": phone,
      "reset_token": token,
    });
  }

  Future<Response> resetPassword(
    String resetToken,
    String phone,
    String password,
    String confirmPassword,
  ) async {
    return await apiClient.postData(AppConstants.RESET_PASSWORD_URI, {
      "_method": "put",
      "phone": phone,
      "reset_token": resetToken,
      "password": password,
      "confirm_password": confirmPassword,
    });
  }

  Future<bool> saveUserToken(String token) async {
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
      // await FirebaseMessaging.instance.unsubscribeFromTopic(AppConstants.TOPIC);
    }
    await sharedPreferences.remove(AppConstants.TOKEN);
    await sharedPreferences.remove(AppConstants.USER_ADDRESS);
    return true;
  }

  Future<void> saveUserNumberAndPassword(String number, String password) async {
    try {
      await sharedPreferences.setString(AppConstants.USER_PASSWORD, password);
      await sharedPreferences.setString(AppConstants.USER_NUMBER, number);
    } catch (e) {
      rethrow;
    }
  }

  String getUserNumber() {
    return sharedPreferences.getString(AppConstants.USER_NUMBER) ?? "";
  }

  String getUserPassword() {
    return sharedPreferences.getString(AppConstants.USER_PASSWORD) ?? "";
  }

  bool isNotificationActive() {
    return sharedPreferences.getBool(AppConstants.NOTIFICATION) ?? true;
  }

  void setNotificationActive(bool isActive) {
    if (isActive) {
      updateToken();
    } else {
      if (!GetPlatform.isWeb) {
        // FirebaseMessaging.instance.unsubscribeFromTopic(AppConstants.TOPIC);
      }
    }
    sharedPreferences.setBool(AppConstants.NOTIFICATION, isActive);
  }

  Future<bool> clearUserNumberAndPassword() async {
    await sharedPreferences.remove(AppConstants.USER_PASSWORD);
    return await sharedPreferences.remove(AppConstants.USER_NUMBER);
  }
}

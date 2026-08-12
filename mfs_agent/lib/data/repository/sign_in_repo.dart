import 'dart:async';
import 'dart:convert';

import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/data/api/encrypted_query_payload.dart';
import 'package:agentapp/data/api/services/sign_in_api_service.dart';
import 'package:agentapp/data/model/body/user_presence_request_param.dart';
import 'package:agentapp/data/model/response/device_info.dart';
import 'package:agentapp/data/model/response/user_presence_response.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/util/app_constants.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/device_identifier_service.dart';

class SignInRepo {
  final ApiClient apiClient;
  final SignInApiService signInApiService;
  final SharedPreferences sharedPreferences;

  SignInRepo({
    required this.apiClient,
    required this.signInApiService,
    required this.sharedPreferences,
  });

  /// Agent presence check. Params travel as a typed [UserPresenceRequestParam]
  /// in `@Extras()` (never `@Query`), so `PayloadEncryptionInterceptor` can
  /// encrypt them into a single `?data=` param on allowlisted endpoints.
  ///
  /// Throws [DioException] on a non-2xx / transport failure — the caller owns
  /// the error UX.
  Future<UserPresenceResponse> checkUserStatus(String phoneNumber) async {
    return await signInApiService.getUserPresence({
      kEncryptedQueryExtra: UserPresenceRequestParam(userNumber: phoneNumber),
    });
  }

  Future<Response> login(String? phoneNumber, String pin) async {
    return await apiClient.postData(
      AppConstants.LOGIN_URI,
      {
        "msisdn": phoneNumber,
        "pin": base64.encode(utf8.encode(pin)),
        "deviceId": await DeviceIdentifierService.getId()
      },
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
      },
    );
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
    return true;
  }

  // Check device info
  Future<Response> checkDeviceInfo(String? phoneNumber, String pin) async {
    DeviceInfo deviceInfo = await getDeviceInfo();
    // deviceInfo.deviceId = "device1";
    var body = {
      'msisdn': phoneNumber,
      "pin": base64.encode(utf8.encode(pin)),
      "deviceInfo": deviceInfo.toJson(),
    };
    return await apiClient.postData(
      AppConstants.CHECK_DEVICE,
      body,
    );
  }
}

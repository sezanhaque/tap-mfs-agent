import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:mfs_agent/data/api/api_client.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RegistrationRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  RegistrationRepo({
    @required this.apiClient,
    @required this.sharedPreferences,
  });

  Future<Response> registerUser(
    String mobileNumber,
    String pin,
    String firstName,
    String lastName,
    String gender,
    String accountType,
    String occupation,
    String mno,
  ) async {
    return await apiClient.postData(
      AppConstants.REGISTRATION_URI,
      {
        "mobileNumber": mobileNumber,
        "pin": base64.encode(utf8.encode(pin)),
        "firstName": firstName,
        "lastName": lastName,
        "gender": gender,
        "accountType": accountType,
        "occupation": occupation,
        "mno": mno,
      },
    );
  }

  String getUserMobileNumber() {
    return sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER) ?? "";
  }

  String getUserMno() {
    return sharedPreferences.getString(AppConstants.USER_MNO) ?? "";
  }
}

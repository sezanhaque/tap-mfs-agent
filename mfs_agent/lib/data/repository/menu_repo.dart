import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:mfs_agent/data/api/api_client.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MenuRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  MenuRepo({@required this.apiClient, @required this.sharedPreferences});

  Future<Response> pinUpdate(String oldPin, String newPin) async {
    String token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);
    return await apiClient.postData(
      AppConstants.PIN_UPDATE,
      {
        "oldPin": base64.encode(utf8.encode(oldPin)),
        "newPin": base64.encode(utf8.encode(newPin)),
      },
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }
}

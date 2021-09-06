import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:mfs_agent/data/api/api_client.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  HomeRepo({@required this.apiClient, @required this.sharedPreferences});

  Future<Response> balanceCheck() async {
    // String token =  sharedPreferences.getString(AppConstants.TOKEN);
    String token =
        "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIwMTcyNzI2MjQ5MCIsImV4cCI6MTYzMDk2NjAxOCwiaWF0IjoxNjMwOTYzMDE4fQ.Ux-Zkf3Jpqn3CoXeKebXFAqjNXMOwRWBR5ogpS83WW4";
    String phonenumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);
    return await apiClient.postData(
      AppConstants.BALANCE_CHECK,
      {},
      headers: {"msisdn": "01727262490", 'Authorization': 'Bearer $token'},
    );
  }
}

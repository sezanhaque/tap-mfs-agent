import 'dart:async';

import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helper/app_utlis.dart';

class HomeRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  HomeRepo({required this.apiClient, required this.sharedPreferences});

  Future<Response> balanceCheck() async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;

    print("Check balance Token: ${token}");
    print("Phone number: ${phonenumber}");
    return await apiClient.postData(
      AppConstants.BALANCE_CHECK,
      {},
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  String getUserMobile() {
    return sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER) ?? "";
  }

  String getUserName() {
    return sharedPreferences.getString(AppConstants.AGENT_USER_NAME) ?? "";
  }
}

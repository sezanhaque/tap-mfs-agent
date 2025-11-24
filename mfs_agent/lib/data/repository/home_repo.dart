import 'dart:async';

import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  HomeRepo({required this.apiClient, required this.sharedPreferences});

  Future<Response> balanceCheck() async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phoneNumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;

    print("Check balance Token: $token");
    print("Phone number: $phoneNumber");
    return await apiClient.postData(
      AppConstants.BALANCE_CHECK,
      {},
      headers: {"msisdn": phoneNumber, 'Authorization': 'Bearer $token'},
    );
  }

  String getUserMobile() {
    return sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER) ?? "";
  }

  String getUserName() {
    return sharedPreferences.getString(AppConstants.AGENT_USER_NAME) ?? "";
  }
}

// ignore_for_file: non_constant_identifier_names

import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReceiptDetailsRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  ReceiptDetailsRepo(
      {@required this.apiClient, @required this.sharedPreferences});

  /// Get Receipt data
  Future<Response> getReceiptData(
      {String transactionId, String transactionType}) async {
    String token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);

    return await apiClient.getData(
      AppConstants.Get_RECEIPT_DOWNLOAD_DATA +
          "transactionId=$transactionId&transactionType=$transactionType",
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }
}

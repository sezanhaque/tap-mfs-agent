// ignore_for_file: non_constant_identifier_names

import 'dart:developer';

import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReceiptDetailsRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  static const String TAG = "ReceiptDetailsRepo";

  ReceiptDetailsRepo({
    required this.apiClient,
    required this.sharedPreferences,
  });

  /// Get Receipt data
  Future<Response> getReceiptData({
    required String transactionId,
    required String transactionType,
  }) async {
    String token = sharedPreferences.getString(AppConstants.TOKEN)!;
    String msisdn = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;

    log(
      "##### Getting receipt data ##### \ntransactionId: $transactionId \ntransactionType: $transactionType",
      name: TAG,
    );

    return await apiClient.getData(
      "${AppConstants.Get_RECEIPT_DOWNLOAD_DATA}transactionId=$transactionId&transactionType=$transactionType",
      headers: {"msisdn": msisdn, 'Authorization': 'Bearer $token'},
    );
  }
}

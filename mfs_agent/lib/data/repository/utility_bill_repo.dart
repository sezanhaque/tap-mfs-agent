import 'dart:developer';

import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Repository class for utility bills.
///
/// This class provides methods to:
/// - fetch utility list with payload,
/// - fetch utility bill details,
/// - fetch fees and charges,
/// - submit utility bill,
/// - check balance.
///
/// @author: Sayedul Haque Sarker
///
/// @email: sezansarker@gmail.com
class UtilityBillRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  static const String TAG = "UtilityBillRepo";

  /// API version used to construct endpoint URLs.
  final String API_VERSION = "/api/v1";

  UtilityBillRepo({required this.apiClient, required this.sharedPreferences});

  /// Fetch utility list with payload.
  Future<Response> fetchUtilityListWithPayload(
      {required String billerCode}) async {
    log("##### fetch utility list with payload ##### \nbillerCode: $billerCode",
        name: TAG);

    String token = sharedPreferences.getString(AppConstants.TOKEN)!;
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;

    return await apiClient.postData(
        AppConstants.GET_UTILITY_LIST_PAYLOAD, {"billerCode": billerCode},
        headers: {"msisdn": phoneNumber, "Authorization": "Bearer $token"});
  }

  /// Fetch Utility Bill Details
  Future<Response> fetchUtilityBillDetails(
      {required String notificationNumber,
      required String billerCode,
      required Map<String, dynamic> data,
      required String serviceName}) async {
    String token = sharedPreferences.getString(AppConstants.TOKEN)!;
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;

    var body = {
      "accountNumber": phoneNumber,
      "notificationNumber": notificationNumber == ""
          ? sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)
          : notificationNumber,
      "billerCode": billerCode,
      "channel": "agent",
      "data": data
    };

    final String uri =
        API_VERSION + serviceName + AppConstants.FETCH_UTILITY_BILL_DETAILS;

    log("##### fetch utility bill details ##### \nnotificationNumber: $notificationNumber, \nbillerCode: $billerCode, \ndata: $data, \nserviceName: $serviceName, \nbody: $body, \nuri: $uri",
        name: TAG);

    return await apiClient.postData(uri, body,
        headers: {"msisdn": phoneNumber, "Authorization": "Bearer $token"});
  }

  /// Fetch Fees and Charges
  Future<Response> fetchFeesAndCharges(
      {required String transactionType, required double amount}) async {
    String token = sharedPreferences.getString(AppConstants.TOKEN)!;
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;

    var body = {
      "fromUserNumber": phoneNumber,
      "toUserNumber": phoneNumber,
      "transactionType": transactionType,
      "amount": amount
    };

    log("##### fetch fees and charges ##### \ntransactionType: $transactionType, \namount: $amount, \nbody: $body, \nphoneNumber: $phoneNumber",
        name: TAG);

    return await apiClient.postData(AppConstants.GETFEESANDCHARGES, body,
        headers: {"msisdn": phoneNumber, 'Authorization': 'Bearer $token'});
  }

  /// Submit Utility Bill
  Future<Response> submitUtilityBill(
      {required String serviceName,
      required String billerCode,
      required Map<String, dynamic> data}) async {
    String token = sharedPreferences.getString(AppConstants.TOKEN)!;
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;

    var body = {
      "billerCode": billerCode,
      "channel": "agent",
      "data": data,
    };

    final String uri =
        API_VERSION + serviceName + AppConstants.SUBMIT_UTILITY_PAYMENT;

    log("##### submit utility bill ##### \nserviceName: $serviceName, \nbillerCode: $billerCode,\ndata: $data, \nuri: $uri",
        name: TAG);

    return await apiClient.postData(uri, body,
        headers: {"msisdn": phoneNumber, "Authorization": "Bearer $token"});
  }

  /// Check Balance
  Future<Response> checkBalance() async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;

    log("##### check balance ##### \nphoneNumber: $phoneNumber,", name: TAG);

    return await apiClient.postData(
      AppConstants.BALANCE_CHECK,
      {},
      headers: {"msisdn": phoneNumber, 'Authorization': 'Bearer $token'},
    );
  }
}

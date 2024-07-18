import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

class InstituteRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  InstituteRepo({@required this.sharedPreferences, @required this.apiClient});

  /// Function to get the list of Institution list
  Future<Response> getInstitutionList() async {
    String token = sharedPreferences.getString(AppConstants.TOKEN);
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);
    return await apiClient.getData(
      AppConstants.GET_INSTITUTION_LIST,
      headers: {"msisdn": phoneNumber, 'Authorization': 'Bearer $token'},
    );
  }

  /// Function to fetch Institution config data.
  Future<Response> fetchInstitutionConfigData(
      {@required int instituteId}) async {
    String token = sharedPreferences.getString(AppConstants.TOKEN);
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);
    var body = {"instituteId": instituteId};

    return await apiClient.postData(
      AppConstants.GET_INSTITUTION_PREVIEW_PAYMENT,
      body,
      headers: {"msisdn": phoneNumber, 'Authorization': 'Bearer $token'},
    );
  }

  /// Function to get Institution Preview Payment
  Future<Response> getInstitutionPreviewPayment(
      {String code,
      String billNumber,
      String key1,
      String notificationNumber}) async {
    String token = sharedPreferences.getString(AppConstants.TOKEN);
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);

    // var body = {
    //   "accountNumber": phoneNumber,
    //   "code": code,
    //   "fields": {
    //     "billNumber": double.parse(billNumber),
    //     "key1": key1,
    //     "notificationNumber": notificationNumber != "" ? notificationNumber : phoneNumber
    //   }
    // };

    var body = {
      "accountNumber": phoneNumber,
      "code": "AMCCTG",
      "fields": {
        "billNumber": 402,
        "key1": "07_092024",
        "notificationNumber":
            notificationNumber != "" ? notificationNumber : phoneNumber
      }
    };

    return await apiClient.postData(
      AppConstants.GET_INSTITUTION_PREVIEW_PAYMENT,
      body,
      headers: {"msisdn": phoneNumber, 'Authorization': 'Bearer $token'},
    );
  }

  /// Get Institute Fee Charge.
  Future<Response> getInstitutionFeeCharge(
      {String toUserNumber, String transactionType, double amount}) async {
    String token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);

    var body = {
      "fromUserNumber": phonenumber,
      "toUserNumber": toUserNumber,
      "transactionType": transactionType,
      "amount": amount
    };

    print(body);

    return await apiClient.postData(
        AppConstants.GET_INSTITUTION_FEE_CHARGE, body,
        headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'});
  }

  /// Submit Dynamic Institution Payment
  Future<Response> dynamicInstitutionPaymentSubmit({
    String amount,
    String transactionId,
    String pin,
  }) async {
    String token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);

    var body = {
      "amount": amount,
      "transactionId": transactionId,
      "pin": pin,
    };

    // return await apiClient
    //     .postData(AppConstants.SUBMIT_INSTITUTE_PAYMENT, body, headers: {
    //   "msisdn": phonenumber,
    //   'Authorization': 'Bearer $token',
    //   "requestTime": DateTime.now().toString(),
    //   'Content-Type': 'application/json'
    // });

    /// Mock response for testing
    return Response(statusCode: 200, body: {
      "message":
          "Paid Tk 10.00 to AMCCTG for Roll. No 402. Fee: TK 0.10.Balance Tk 910975.82. TxID: BPOWL62UWNS7BL. Download App: https://cutt.ly/ARGH1zP(10011)",
      "transactionId": "BPOWL62UWNS7BL"
    });
  }
}

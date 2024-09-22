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
      AppConstants.INSTITUTION_CONFIG_DATA,
      body,
      headers: {"msisdn": phoneNumber, 'Authorization': 'Bearer $token'},
    );
  }

  /// Function to get Institution Preview Payment.
  Future<Response> fetchInstitutionPreviewPayment(
      {String code, Map<String, dynamic> fields}) async {
    String token = sharedPreferences.getString(AppConstants.TOKEN);
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);

    var body = {"accountNumber": phoneNumber, "code": code, "fields": fields};

    return await apiClient.postData(
      AppConstants.GET_INSTITUTION_PREVIEW_PAYMENT,
      body,
      headers: {"msisdn": phoneNumber, 'Authorization': 'Bearer $token'},
    );
  }
}

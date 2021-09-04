import 'package:flutter/foundation.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:mfs_agent/data/api/api_client.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BillPayRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  String tempphone = "01727262490";

  String getUserToken() {
    return sharedPreferences.getString(AppConstants.TOKEN) ?? "";
  }

  BillPayRepo({@required this.sharedPreferences, @required this.apiClient});

  Future<Response> getNidServicesList() async {
    String temptoken =
        "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIwMTcyNzI2MjQ5MCIsImV4cCI6MTYzMDc3MDUyMywiaWF0IjoxNjMwNzY3NTIzfQ.205llrIoafFEfg3mXp78rYBDlfoZ9Jw6-gJoVk1XFGA";

    return await apiClient.getData(AppConstants.NID_SERVICES_LIST,
        headers: {"msisdn": tempphone, 'Authorization': 'Bearer $temptoken'});
  }

  Future<Response> nidFeePayment({
    String nidNo,
    String correctionType,
    String notificationNumber,
    String pin,
    String serviceType = 'correction',
  }) async {
    String temptoken =
        "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIwMTcyNzI2MjQ5MCIsImV4cCI6MTYzMDc3MzYyMywiaWF0IjoxNjMwNzcwNjIzfQ.KcD_-EEKO3DAAWGPlTkqoGSCqUf1-ER2uRGKd-sz3W4";
    var body = {
      nidNo: nidNo,
      correctionType: correctionType,
      notificationNumber: notificationNumber,
      pin: pin,
      serviceType: serviceType
    };
    return await apiClient.postData(AppConstants.NID_FEE_PAYMENT, body,
        headers: {"msisdn": tempphone, 'Authorization': 'Bearer $temptoken'});
  }
}

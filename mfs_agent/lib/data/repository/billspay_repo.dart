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

  String get tempToken =>
      "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIwMTcyNzI2MjQ5MCIsImV4cCI6MTYzMDg3Nzk4OCwiaWF0IjoxNjMwODc0OTg4fQ.IvVSwDbH840VxJCmJoieJpg6BjJmCGPQfL2N81KdMDU";
  BillPayRepo({@required this.sharedPreferences, @required this.apiClient});

  Future<Response> getNidServicesList() async {
    return await apiClient.getData(AppConstants.NID_SERVICES_LIST,
        headers: {"msisdn": tempphone, 'Authorization': 'Bearer $tempToken'});
  }

  Future<Response> nidFeePayment({
    String nidNo,
    String correctionType,
    String notificationNumber,
    String pin,
    String serviceType = 'correction',
  }) async {
    var body = {
      nidNo: nidNo,
      correctionType: correctionType,
      notificationNumber: notificationNumber,
      pin: pin,
      serviceType: serviceType
    };
    return await apiClient.postData(AppConstants.NID_FEE_PAYMENT, body,
        headers: {"msisdn": tempphone, 'Authorization': 'Bearer $tempToken'});
  }
}

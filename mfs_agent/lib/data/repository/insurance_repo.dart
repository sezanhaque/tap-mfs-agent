import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InsuranceRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  InsuranceRepo({required this.apiClient, required this.sharedPreferences});

  /// Fetch Insurance List
  Future<Response> fetchInsuranceList() async {
    String token = sharedPreferences.getString(AppConstants.TOKEN)!;
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;

    return await apiClient.getData(AppConstants.GET_INSURANCE_LIST,
        headers: {"msisdn": phoneNumber, "Authorization": "Bearer $token"});
  }

  /// Fetch Insurance config data
  Future<Response> fetchInsuranceConfigData({required int insuranceId}) async {
    String token = sharedPreferences.getString(AppConstants.TOKEN)!;
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;

    var body = {"insurance_id": insuranceId};

    return await apiClient.postData(AppConstants.INSURANCE_CONFIG_DATA, body,
        headers: {"msisdn": phoneNumber, "Authorization": "Bearer $token"});
  }

  /// Fetch Insurance Preview Payment
  Future<Response> fetchInsurancePreviewPayment(
      {required String code, required Map<String, dynamic> fields}) async {
    String token = sharedPreferences.getString(AppConstants.TOKEN)!;
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;

    var body = {"accountNumber": phoneNumber, "code": code, "fields": fields};

    return await apiClient.postData(
        AppConstants.GET_INSURANCE_PREVIEW_PAYMENT, body,
        headers: {"msisdn": phoneNumber, "Authorization": "Bearer $token"});
  }
}

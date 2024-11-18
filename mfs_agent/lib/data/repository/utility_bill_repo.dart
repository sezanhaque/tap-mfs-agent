import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Repository class for utility bill.
///
/// Currently, this is used to:
/// * Insurance company list
class UtilityBillRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  UtilityBillRepo({required this.apiClient, required this.sharedPreferences});

  /// Fetch utility list with payload.
  Future<Response> fetchUtilityListWithPayload() async {
    String token = sharedPreferences.getString(AppConstants.TOKEN)!;
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;

    return await apiClient.postData(
        AppConstants.GET_UTILITY_LIST_PAYLOAD, {"billerCode": "INSURANCE"},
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
      "notificationNumber": notificationNumber,
      "billerCode": billerCode,
      "data": data
    };

    final String uri = AppConstants.UTILITY_BILL_PREFIX +
        serviceName +
        AppConstants.FETCH_UTILITY_BILL_DETAILS;

    return await apiClient.postData(uri, body,
        headers: {"msisdn": phoneNumber, "Authorization": "Bearer $token"});
  }
}

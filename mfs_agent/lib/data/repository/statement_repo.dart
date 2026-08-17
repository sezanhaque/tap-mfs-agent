import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StatementRepo {
  ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  StatementRepo({required this.sharedPreferences, required this.apiClient});

  Future<Response> getStatementData() async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;
    Response response = await apiClient.postData(
      AppConstants.MINI_STATEMENT,
      {},
      headers: {"msisdn": phoneNumber, 'Authorization': 'Bearer $token'},
    );
    return response;
  }

  /// Get the implemented receipt config data
  Future<Response> getReceiptConfigData() async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;
    Response response = await apiClient.getData(
      AppConstants.GET_RECEIPT_CONFIG_DATA,
      headers: {"msisdn": phoneNumber, 'Authorization': 'Bearer $token'},
    );
    return response;
  }
}

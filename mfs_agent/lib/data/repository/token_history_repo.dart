import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TokenHistoryRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  TokenHistoryRepo({required this.sharedPreferences, required this.apiClient});

  Future<Response> fetchTokens() async {
    String token = sharedPreferences.getString(AppConstants.TOKEN)!;
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;

    return await apiClient.getData(
      AppConstants.FETCH_TOKENS,
      headers: {"msisdn": phoneNumber, 'Authorization': 'Bearer $token'},
    );
  }
}

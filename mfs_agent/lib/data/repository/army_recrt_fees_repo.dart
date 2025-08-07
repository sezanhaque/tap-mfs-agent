import 'package:get/get_connect/http/src/response/response.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../util/app_constants.dart';
import '../api/api_client.dart';

class ArmyRecrtFeesRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  ArmyRecrtFeesRepo({required this.apiClient, required this.sharedPreferences});

  /// Fetch Army Recruitment Fees List
  Future<Response> fetchArmyRecrtFeesList() async {
    String token = sharedPreferences.getString(AppConstants.TOKEN)!;
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;

    return await apiClient.postData(
        AppConstants.POST_ARMY_RECRUIT_FEES_LIST, {},
        headers: {"msisdn": phoneNumber, "Authorization": "Bearer $token"});
  }
}

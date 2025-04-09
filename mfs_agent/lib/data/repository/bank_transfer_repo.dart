import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BankTransferRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  BankTransferRepo({required this.apiClient, required this.sharedPreferences});

  Future<Response> fetchBankTransferList() async {
    String token = sharedPreferences.getString(AppConstants.TOKEN)!;
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;

    return await apiClient.get(AppConstants.GET_BANK_TRANSFER_LIST,
        headers: {"msisdn": phoneNumber, "Authorization": "Bearer $token"});
  }
}

import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:get/get.dart';

class TokenHistoryRepo {
  final ApiClient apiClient;

  TokenHistoryRepo({required this.apiClient});

  /// Fetches the token service list from the API.
  Future<Response> fetchTokenServiceList() async {
    return await apiClient.getData(
      AppConstants.FETCH_TOKEN_SERVICE_LIST,
    );
  }

  /// Fetch Prepaid Tokens from the API.
  Future<Response> fetchPrepaidTokens(
      {required String meterNumber, required String serviceCode}) async {
    return await apiClient.postData(
      AppConstants.FETCH_PREPAID_TOKENS,
      {"meterNumber": meterNumber, "code": serviceCode},
    );
  }
}

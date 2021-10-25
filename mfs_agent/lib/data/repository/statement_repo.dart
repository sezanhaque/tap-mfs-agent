import 'package:flutter/cupertino.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:mfs_agent/data/api/api_client.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StatementRepo {
  ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  StatementRepo({@required this.sharedPreferences, @required this.apiClient});

  Future<Response> getStatementData() async {
    String token = sharedPreferences.getString(AppConstants.TOKEN);
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);
    Response _response = await apiClient.postData(
      AppConstants.MINI_STATEMENT,
      {},
      headers: {"msisdn": phoneNumber, 'Authorization': 'Bearer $token'},
    );
    return _response;
  }
}

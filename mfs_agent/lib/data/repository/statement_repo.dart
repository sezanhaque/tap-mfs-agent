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
    Response _response = await apiClient.postData(
      AppConstants.MINI_STATEMENT,
      {},
      headers: {"msisdn": phoneNumber, 'Authorization': 'Bearer $token'},
    );
    return _response;
  }

  /// Get the implemented receipt config data
  Future<Response> getReceiptConfigData() async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;
    Response _response = await apiClient.getData(
      AppConstants.GET_RECEIPT_CONFIG_DATA,
      headers: {"msisdn": phoneNumber, 'Authorization': 'Bearer $token'},
    );
    return _response;
  }

  /// Get Polli Bidyut Prepaid Receipt
  Future<Response> REBPrepaidReceipt({required String trxId}) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;
    return await apiClient.getData(AppConstants.REBPrepaidReceipt + trxId,
        headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'});
  }

  /// Get REB Postpaid Receipt
  Future<Response> REBPostpaidReceipt({required String trxId}) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;
    return await apiClient.getData(AppConstants.REBPostpaidReceipt + trxId,
        headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'});
  }

  /// Get BPDBPR Receipt
  Future<Response> BPDBPRReceipt({required String trxId}) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;
    return await apiClient.getData(AppConstants.BPDBPRReceipt + trxId,
        headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'});
  }

  /// Get DPDC PostPaid Receipt
  Future<Response> DPDCPostPaidReceipt({required String trxId}) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;
    return await apiClient.getData(AppConstants.DPDCPostPaidReceipt + trxId,
        headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'});
  }

  /// Get DPDC Prepaid Receipt
  Future<Response> DPDCPrepaidReceipt({required String trxId}) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;
    return await apiClient.getData(AppConstants.DPDCPrepaidReceipt + trxId,
        headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'});
  }

  /// Get Statement Receipt
  Future<Response> StatementReceipt({String? code, String? txCode}) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;
    var body = {
      'code': code,
      'txCode': txCode,
    };
    return await apiClient.postData(
      AppConstants.StatementReceipt,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }
}

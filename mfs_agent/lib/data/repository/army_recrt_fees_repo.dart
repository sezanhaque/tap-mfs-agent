import 'package:get/get_connect/http/src/response/response.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/army_recruitment_fees/get_bill/request/army_recrt_get_bill_request_model.dart';
import '../../models/army_recruitment_fees/payment/request/army_recrt_pay_bill_request_model.dart';
import '../../util/app_constants.dart';
import '../api/api_client.dart';

class ArmyRecrtFeesRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  ArmyRecrtFeesRepo({required this.apiClient, required this.sharedPreferences});

  /// Fetch Army Recruitment Fees List
  Future<Response> getList() async {
    String token = sharedPreferences.getString(AppConstants.TOKEN)!;
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;

    return await apiClient.getData(AppConstants.GET_ARMY_RECRUIT_FEES_LIST,
        headers: {"msisdn": phoneNumber, "Authorization": "Bearer $token"});
  }

  /// Fetch Army Recruitment Fees Bill Details
  ///
  /// @param [ArmyRecrtGetBillRequestModel] body
  Future<Response> fetchBill(ArmyRecrtGetBillRequestModel body) async {
    String token = sharedPreferences.getString(AppConstants.TOKEN)!;
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;

    return await apiClient.postData(
        AppConstants.FETCH_ARMY_RECRUIT_BILL, body.toJson(),
        headers: {"msisdn": phoneNumber, "Authorization": "Bearer $token"});
  }

  /// Pay Army Recruitment Fees Bill
  ///
  ///@param [ArmyRecrtPayBillRequestModel] body
  Future<Response> payBill(ArmyRecrtPayBillRequestModel body) async {
    String token = sharedPreferences.getString(AppConstants.TOKEN)!;
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;

    return await apiClient.postData(
        AppConstants.POST_ARMY_RECRUIT_PAY_BILL, body.toJson(),
        headers: {"msisdn": phoneNumber, "Authorization": "Bearer $token"});
  }

  /// Fetch Fees and Charges
  /// 
  /// @param [transactionType] type of transaction
  /// @param [amount] amount for which fees and charges are to be fetched
  Future<Response> fetchFeesAndCharges(
      {required String transactionType, required double amount}) async {
    String token = sharedPreferences.getString(AppConstants.TOKEN)!;
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!;

    var body = {
      "fromUserNumber": phoneNumber,
      "toUserNumber": phoneNumber,
      "transactionType": transactionType,
      "amount": amount
    };

    return await apiClient.postData(AppConstants.GETFEESANDCHARGES, body,
        headers: {"msisdn": phoneNumber, 'Authorization': 'Bearer $token'});
  }
}

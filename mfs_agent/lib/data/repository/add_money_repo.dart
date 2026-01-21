import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/account_list_request.dart';
import '../../models/add_money_charge_request.dart';
import '../../models/tbl_add_money_complete_request.dart';
import '../../models/tbl_add_money_init_request.dart';
import '../../util/app_constants.dart';
import '../api/api_client.dart';

class AddMoneyRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  AddMoneyRepo({required this.apiClient, required this.sharedPreferences});

  Future<Response> getAccountList(
    String bankCode,
    int linkedAccountListType,
  ) async {
    return await apiClient.postData(
      AppConstants.accountListUri,
      AccountListRequest(
        bankCode: bankCode,
        linkedAccountListType: linkedAccountListType,
      ).toJson(),
    );
  }

  Future<Response> getAddMoneyCharge(String amount, String bankCode) async {
    return await apiClient.postData(
      AppConstants.addMoneyChargeUri,
      AddMoneyChargeRequest(amount: amount, bankCode: bankCode).toJson(),
    );
  }

  Future<Response> tblAddMoneyInit({
    required String accountName,
    required String accountNumber,
    required String purpose,
    required String amount,
    required bool isSave,
    required String bankCode,
  }) async {
    return await apiClient.postData(
      AppConstants.tblAddMoneyInitUri,
      TBLAddMoneyInitRequest(
        accountName: accountName,
        accountNumber: accountNumber,
        purpose: purpose,
        amount: amount,
        isSave: isSave,
        bankCode: bankCode,
      ).toJson(),
    );
  }
  
  Future<Response> getCurrentBalance() async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phoneNumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    
    return await apiClient.postData(
      AppConstants.BALANCE_CHECK,
      {},
      headers: {"msisdn": phoneNumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> tblAddMoneyComplete({
    required String? transactionId,
    required String otp,
  }) async {
    return await apiClient.postData(
      AppConstants.tblAddMoneyCompleteUri,
      TBLAddMoneyCompleteRequest(
        transactionId: transactionId,
        otp: otp,
      ).toJson(),
    );
  }
}

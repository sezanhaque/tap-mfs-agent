import 'package:get/get.dart';
import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/models/account_list_request.dart';
import 'package:agentapp/models/add_money_charge_request.dart';
import 'package:agentapp/models/add_money_charge_response.dart';
import 'package:agentapp/models/tbl_add_money_init_request.dart';
import 'package:agentapp/models/tbl_add_money_init_response.dart';
import 'package:agentapp/models/tbl_add_money_complete_request.dart';
import 'package:agentapp/models/tbl_add_money_complete_response.dart';
import 'package:agentapp/util/app_constants.dart';

class AddMoneyProvider extends GetxService {
  final ApiClient apiClient;

  AddMoneyProvider({required this.apiClient});

  Future<Response> getAccountList(AccountListRequest request) async {
    return await apiClient.postData(
      AppConstants.accountListUri,
      request.toJson(),
    );
  }

  Future<Response> getAddMoneyCharge(AddMoneyChargeRequest request) async {
    return await apiClient.postData(
      AppConstants.addMoneyChargeUri,
      request.toJson(),
    );
  }

  Future<Response> tblAddMoneyInit(TBLAddMoneyInitRequest request) async {
    return await apiClient.postData(
      AppConstants.tblAddMoneyInitUri,
      request.toJson(),
    );
  }

  Future<Response> tblAddMoneyComplete(TBLAddMoneyCompleteRequest request) async {
    return await apiClient.postData(
      AppConstants.tblAddMoneyCompleteUri,
      request.toJson(),
    );
  }
}

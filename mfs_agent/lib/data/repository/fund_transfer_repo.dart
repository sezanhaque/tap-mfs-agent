import 'package:get/get_connect.dart';

import '../../models/fund_transfer/bank_account_link_request_model.dart';
import '../../models/fund_transfer/bank_account_list_request_model.dart';
import '../../models/fund_transfer/fund_transfer_charge_request_model.dart';
import '../../models/fund_transfer/fund_transfer_request_model.dart';
import '../../util/app_constants.dart';
import '../api/api_client.dart';

class FundTransferRepo {
  final ApiClient client;

  FundTransferRepo({required this.client});

  Future<Response> getBankList() async {
    return await client.getData(AppConstants.getBankList);
  }

  Future<Response> fetchBankAccountList(
    BankAccountListRequestModel body,
  ) async {
    return await client.postData(
      AppConstants.fund_transfer_bank_account_list,
      body.toJson(),
    );
  }

  Future<Response> linkAccount(BankAccountLinkRequestModel body) async {
    return await client.postData(AppConstants.bank_link_account, body.toJson());
  }

  Future<Response> getCurrentBalance() async {
    return await client.postData(AppConstants.BALANCE_CHECK, {});
  }

  Future<Response> fetchTransferFee(FundTransferChargeRequestModel body) async {
    return await client.postData(AppConstants.fund_transfer_fee, body.toJson());
  }

  Future<Response> fundTransfer(FundTransferRequestModel body) async {
    return await client.postData(AppConstants.fund_transfer, body.toJson());
  }
}

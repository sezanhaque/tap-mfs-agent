import 'package:get/get.dart';
import 'package:agentapp/data/api/add_money_provider.dart';
import 'package:agentapp/models/account_list_request.dart';
import 'package:agentapp/models/account_list_response.dart';
import 'package:agentapp/models/add_money_charge_request.dart';
import 'package:agentapp/models/add_money_charge_response.dart';
import 'package:agentapp/models/tbl_add_money_init_request.dart';
import 'package:agentapp/models/tbl_add_money_init_response.dart';
import 'package:agentapp/models/tbl_add_money_complete_request.dart';
import 'package:agentapp/models/tbl_add_money_complete_response.dart';

class AddMoneyRepo {
  final AddMoneyProvider addMoneyProvider;

  AddMoneyRepo({required this.addMoneyProvider});

  Future<Response> getAccountList(String bankCode, int linkedAccountListType) async {
    return await addMoneyProvider.getAccountList(
      AccountListRequest(
        bankCode: bankCode,
        linkedAccountListType: linkedAccountListType,
      ),
    );
  }

  Future<Response> getAddMoneyCharge(String amount, String bankCode) async {
    return await addMoneyProvider.getAddMoneyCharge(
      AddMoneyChargeRequest(amount: amount, bankCode: bankCode),
    );
  }

  Future<Response> tblAddMoneyInit({
    required String accountName,
    required String accountNumber,
    required String pin,
    required String purpose,
    required String amount,
    required bool isSave,
    required String bankCode,
  }) async {
    return await addMoneyProvider.tblAddMoneyInit(
      TBLAddMoneyInitRequest(
        accountName: accountName,
        accountNumber: accountNumber,
        pin: pin,
        purpose: purpose,
        amount: amount,
        isSave: isSave,
        bankCode: bankCode,
      ),
    );
  }

  Future<Response> tblAddMoneyComplete({
    required String? transactionId,
    required String otp,
  }) async {
    return await addMoneyProvider.tblAddMoneyComplete(
      TBLAddMoneyCompleteRequest(
        transactionId: transactionId,
        otp: otp,
      ),
    );
  }
}

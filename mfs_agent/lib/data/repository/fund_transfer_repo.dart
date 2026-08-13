import '../../helper/api_utils.dart';
import '../../models/fund_transfer/bank_account_list_request_model.dart';
import '../../models/fund_transfer/bank_account_response_model.dart';
import '../../models/fund_transfer/bank_info_model.dart';
import '../../models/fund_transfer/fund_transfer_charge_request_model.dart';
import '../../models/fund_transfer/fund_transfer_charge_response_model.dart';
import '../../models/fund_transfer/fund_transfer_request_model.dart';
import '../../models/fund_transfer/fund_transfer_response_model.dart';
import '../../util/app_constants.dart';
import '../api/api_client.dart';
import '../api/api_result.dart';

/// Contract for the fund transfer data layer.
///
/// Declared as an interface so the controller can be unit tested against a
/// fake without an [ApiClient], a Dio stack or SharedPreferences.
abstract class FundTransferRepo {
  Future<ApiResult<List<BankInfoModel>>> getBankList();

  Future<ApiResult<List<BankAccountResponseModel>>> fetchBankAccountList(
    BankAccountListRequestModel body,
  );

  Future<ApiResult<double>> getCurrentBalance();

  Future<ApiResult<FundTransferChargeResponseModel>> fetchTransferFee(
    FundTransferChargeRequestModel body,
  );

  Future<ApiResult<FundTransferResponseModel>> fundTransfer(
    FundTransferRequestModel body,
  );
}

class FundTransferRepoImpl implements FundTransferRepo {
  FundTransferRepoImpl({required this.client});

  final ApiClient client;

  @override
  Future<ApiResult<List<BankInfoModel>>> getBankList() async {
    final response = await client.getData(AppConstants.getBankList);
    return ApiUtils.decodeList(response, BankInfoModel.fromJson);
  }

  @override
  Future<ApiResult<List<BankAccountResponseModel>>> fetchBankAccountList(
    BankAccountListRequestModel body,
  ) async {
    final response = await client.postData(
      AppConstants.fund_transfer_bank_account_list,
      body.toJson(),
    );
    return ApiUtils.decodeList(response, BankAccountResponseModel.fromJson);
  }

  @override
  Future<ApiResult<double>> getCurrentBalance() async {
    final response = await client.postData(AppConstants.BALANCE_CHECK, {});

    final Map<String, dynamic>? body = ApiUtils.asMap(response.body);
    if (!ApiUtils.isOk(response) || body == null) {
      return ApiUtils.failure(response);
    }

    // The backend has sent this both as a JSON number and as a string.
    final dynamic raw = body['currentBalance'];
    final double? balance = raw is num
        ? raw.toDouble()
        : double.tryParse(raw?.toString() ?? '');

    if (balance == null) return ApiUtils.failure(response);
    return ApiSuccess(balance);
  }

  @override
  Future<ApiResult<FundTransferChargeResponseModel>> fetchTransferFee(
    FundTransferChargeRequestModel body,
  ) async {
    final response = await client.postData(
      AppConstants.fund_transfer_fee,
      body.toJson(),
    );
    return ApiUtils.decodeObject(
      response,
      FundTransferChargeResponseModel.fromJson,
    );
  }

  @override
  Future<ApiResult<FundTransferResponseModel>> fundTransfer(
    FundTransferRequestModel body,
  ) async {
    final response = await client.postData(
      AppConstants.fund_transfer,
      body.toJson(),
    );
    return ApiUtils.decodeObject(response, FundTransferResponseModel.fromJson);
  }
}

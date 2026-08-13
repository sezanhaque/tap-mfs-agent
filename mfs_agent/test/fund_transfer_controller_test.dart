import 'dart:convert';

import 'package:agentapp/controller/fund_transfer_controller.dart';
import 'package:agentapp/data/api/api_result.dart';
import 'package:agentapp/data/repository/fund_transfer_repo.dart';
import 'package:agentapp/models/fund_transfer/bank_account_list_request_model.dart';
import 'package:agentapp/models/fund_transfer/bank_account_response_model.dart';
import 'package:agentapp/models/fund_transfer/bank_info_model.dart';
import 'package:agentapp/models/fund_transfer/fund_transfer_charge_request_model.dart';
import 'package:agentapp/models/fund_transfer/fund_transfer_charge_response_model.dart';
import 'package:agentapp/models/fund_transfer/fund_transfer_request_model.dart';
import 'package:agentapp/models/fund_transfer/fund_transfer_response_model.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Unit tests for [FundTransferController].
///
/// The controller talks to the [FundTransferRepo] interface, so no ApiClient,
/// Dio stack or network is involved. Snackbars degrade to a `debugPrint` when
/// there is no `Get.context`, so error paths are safe to exercise here.
class _FakeFundTransferRepo implements FundTransferRepo {
  ApiResult<List<BankInfoModel>> bankListResult = const ApiSuccess([]);
  ApiResult<List<BankAccountResponseModel>> accountListResult =
      const ApiSuccess([]);
  ApiResult<double> balanceResult = const ApiSuccess(0);
  ApiResult<FundTransferChargeResponseModel> feeResult = const ApiSuccess(
    FundTransferChargeResponseModel(transactionFee: 0),
  );
  ApiResult<FundTransferResponseModel> transferResult = const ApiSuccess(
    FundTransferResponseModel(statusCode: '000'),
  );

  int transferCallCount = 0;
  int feeCallCount = 0;
  FundTransferRequestModel? lastTransferRequest;

  @override
  Future<ApiResult<List<BankInfoModel>>> getBankList() async => bankListResult;

  @override
  Future<ApiResult<List<BankAccountResponseModel>>> fetchBankAccountList(
    BankAccountListRequestModel body,
  ) async => accountListResult;

  @override
  Future<ApiResult<double>> getCurrentBalance() async => balanceResult;

  @override
  Future<ApiResult<FundTransferChargeResponseModel>> fetchTransferFee(
    FundTransferChargeRequestModel body,
  ) async {
    feeCallCount++;
    return feeResult;
  }

  @override
  Future<ApiResult<FundTransferResponseModel>> fundTransfer(
    FundTransferRequestModel body,
  ) async {
    transferCallCount++;
    lastTransferRequest = body;
    return transferResult;
  }
}

BankInfoModel _bank({
  String code = 'BNK1',
  String name = 'Test Bank',
  bool transferVisible = true,
}) => BankInfoModel(
  bankCode: code,
  bankName: name,
  transferMoneyVisibility: transferVisible,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeFundTransferRepo repo;
  late SharedPreferences prefs;
  late FundTransferController controller;

  setUp(() async {
    // Lets the controller call Get.toNamed without a GetMaterialApp.
    Get.testMode = true;

    SharedPreferences.setMockInitialValues({
      AppConstants.USER_MOBILE_NUMBER: '01700000000',
    });
    prefs = await SharedPreferences.getInstance();
    repo = _FakeFundTransferRepo();
    controller = FundTransferController(repo: repo, sharedPreferences: prefs);
  });

  group('bank list', () {
    test('keeps only transfer-capable banks', () async {
      repo.bankListResult = ApiSuccess([
        _bank(code: 'A', name: 'Alpha Bank'),
        _bank(code: 'B', name: 'Beta Bank', transferVisible: false),
      ]);

      await controller.getBankList();

      expect(controller.bankList.map((b) => b.bankCode), ['A']);
      expect(controller.filteredBankList.length, 1);
    });

    test('search filters case-insensitively', () async {
      repo.bankListResult = ApiSuccess([
        _bank(code: 'A', name: 'Alpha Bank'),
        _bank(code: 'B', name: 'Beta Bank'),
      ]);
      await controller.getBankList();

      controller.searchController.text = 'beta';
      controller.filterBankList();

      expect(controller.filteredBankList.single.bankCode, 'B');
    });

    test('failure leaves the list empty and stops the spinner', () async {
      repo.bankListResult = const ApiFailure(message: 'boom', statusCode: 500);

      await controller.getBankList();

      expect(controller.bankList, isEmpty);
      expect(controller.isBankListLoading.value, isFalse);
    });
  });

  group('account list', () {
    test('surfaces an error message on failure', () async {
      controller.selectBank(_bank());
      repo.accountListResult = const ApiFailure(
        message: 'no accounts',
        statusCode: 500,
      );

      await controller.fetchBankAccountList();

      expect(controller.accountListError.value, 'no accounts');
      expect(controller.bankAccountList, isEmpty);
    });

    test(
      'stays silent for 406/409, which the interceptor already handles',
      () async {
        controller.selectBank(_bank());
        repo.accountListResult = const ApiFailure(
          message: 'session expired',
          statusCode: 409,
        );

        await controller.fetchBankAccountList();

        expect(controller.accountListError.value, isEmpty);
      },
    );

    test('selecting a saved account prefills the transfer fields', () {
      controller.selectSavedAccount(
        const BankAccountResponseModel(
          accountNumber: '1234567890',
          accountName: 'Jane Doe',
        ),
      );

      expect(controller.accountNumberController.text, '1234567890');
      expect(controller.accountHolderNameController.text, 'Jane Doe');
    });
  });

  group('amount validation', () {
    test('rejects null, zero and below-minimum amounts', () {
      expect(controller.getAmountValidationMessage(null), isNotEmpty);
      expect(controller.getAmountValidationMessage(0), isNotEmpty);
      expect(
        controller.getAmountValidationMessage(
          FundTransferController.minTransferAmount - 0.5,
        ),
        isNotEmpty,
      );
    });

    test('rejects above-maximum amounts', () {
      expect(
        controller.getAmountValidationMessage(
          FundTransferController.maxTransferAmount + 1,
        ),
        isNotEmpty,
      );
    });

    test('accepts an in-range amount', () {
      expect(controller.getAmountValidationMessage(100), isEmpty);
    });
  });

  group('balance gate', () {
    setUp(() {
      controller.selectBank(_bank());
      repo.feeResult = const ApiSuccess(
        FundTransferChargeResponseModel(transactionFee: 10),
      );
    });

    test('blocks when amount plus fee exceeds the balance', () async {
      controller.currentBalance.value = '105.00';

      await controller.onAmountNextButtonPressed('100');

      // Fee was fetched, but totalAmount (110) > balance (105) stops the flow.
      expect(controller.totalAmount.value, 110);
      expect(controller.startingBalance.value, 105);
      expect(controller.isButtonLoading.value, isFalse);
    });

    test('allows when amount plus fee fits the balance', () async {
      controller.currentBalance.value = '500.00';

      await controller.onAmountNextButtonPressed('100');

      expect(controller.totalAmount.value, 110);
      expect(controller.projectedBalance, '390.00');
    });

    test('an invalid amount never reaches the fee endpoint', () async {
      controller.currentBalance.value = '500.00';

      await controller.onAmountNextButtonPressed('abc');

      expect(repo.feeCallCount, 0);
    });
  });

  group('submit guard', () {
    test(
      'a second call while one is in flight does not hit the repo',
      () async {
        controller.selectBank(_bank());
        controller.isSubmitting.value = true;

        final bool succeeded = await controller.submitFundTransfer(pin: '1234');

        expect(repo.transferCallCount, 0);
        // The screen keys "clear the PIN field" off this, so a blocked slide
        // must not read as a success.
        expect(succeeded, isFalse);
      },
    );

    // The submit path opens dialogs, so it needs a real overlay context.
    // The return value is what tells the submit screen whether to clear the
    // PIN field, so it is worth exercising properly.
    testWidgets('reports success only for a success status code', (
      tester,
    ) async {
      await tester.pumpWidget(const GetMaterialApp(home: Scaffold()));

      controller.selectBank(_bank());
      repo.transferResult = const ApiSuccess(
        FundTransferResponseModel(statusCode: '000'),
      );

      expect(await controller.submitFundTransfer(pin: '1234'), isTrue);
      expect(repo.lastTransferRequest?.pin, base64.encode(utf8.encode('1234')));
    });

    testWidgets('reports failure for an error status code', (tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: Scaffold()));

      controller.selectBank(_bank());
      repo.transferResult = const ApiSuccess(
        FundTransferResponseModel(statusCode: '999', message: 'declined'),
      );

      expect(await controller.submitFundTransfer(pin: '1234'), isFalse);
      expect(controller.isSubmitting.value, isFalse);
    });

    testWidgets('reports failure when the request itself fails', (
      tester,
    ) async {
      await tester.pumpWidget(const GetMaterialApp(home: Scaffold()));

      controller.selectBank(_bank());
      repo.transferResult = const ApiFailure(message: 'boom', statusCode: 500);

      expect(await controller.submitFundTransfer(pin: '1234'), isFalse);
    });
  });

  group('resetFlow', () {
    test('clears everything belonging to the previous attempt', () {
      controller.selectBank(_bank());
      controller.accountNumberController.text = '123';
      controller.accountHolderNameController.text = 'Jane';
      controller.amount.value = 100;
      controller.transactionFee.value = 10;
      controller.totalAmount.value = 110;
      controller.currentBalance.value = '500.00';
      controller.isPinValid.value = true;
      controller.shouldSaveAccount.value = true;

      controller.resetFlow();

      expect(controller.selectedBank, isNull);
      expect(controller.accountNumberController.text, isEmpty);
      expect(controller.accountHolderNameController.text, isEmpty);
      expect(controller.amount.value, 0);
      expect(controller.transactionFee.value, 0);
      expect(controller.totalAmount.value, 0);
      expect(controller.currentBalance.value, isEmpty);
      expect(controller.isPinValid.value, isFalse);
      expect(controller.shouldSaveAccount.value, isFalse);
    });
  });
}

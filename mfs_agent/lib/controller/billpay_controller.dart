import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/data/model/response/nid_service_model.dart';
import 'package:mfs_agent/data/model/response/response_model.dart';
import 'package:mfs_agent/data/repository/billspay_repo.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/models/institution_model.dart';
import 'package:mfs_agent/view/commonComponents/custom_snackbar.dart';
import 'package:mfs_agent/view/screens/transactions/trns_helper.dart';
import 'package:mfs_agent/view/screens/transactions/trns_submit_screen.dart';

class TrnsController extends GetxController implements GetxService {
  final BillPayRepo billPayRepo;

  @override
  void onInit() {
    print('HomePageController initialized $_billType');
    fetchBalance();
    // checkBalanceAndFetchCharges();
  }

  TrnsController({@required this.billPayRepo});

  final formKey = GlobalKey<FormBuilderState>();
  List<NidServiceModel> _nidServices;
  InstitutionModel selectedInstitution;
  bool _isLoading = false;
  bool pinValid = false;
  String ErrorMessage = "";
  int selectedBillUserType = BillUserType.Self.index;
  FocusNode f1 = FocusNode();
  double chargeAmount = 0;
  double walletBanance = 0;

  String userPinInput;
  int _billType;
  NidServiceModel selectedCorrectionType;
  TextEditingController recipientPhoneNumberController =
      new TextEditingController(text: "");
  TextEditingController recipientShortName =
      new TextEditingController(text: "");
  TextEditingController amountTextController =
      new TextEditingController(text: "");
  TextEditingController nidNumberTextController =
      new TextEditingController(text: "");

  bool get isLoading => _isLoading;

  List<NidServiceModel> get getNidServices => _nidServices;
  bool checkFieldHasError(formControlName) {
    if (formKey.currentState != null &&
        formKey.currentState.fields != null &&
        formKey.currentState.fields.containsKey(formControlName)) {
      return formKey?.currentState?.fields[formControlName]?.hasError;
    }
    print('here');
    return false;
  }

  backToHome() {
    resetValues();
    Get.offAllNamed(RouteHelper.getDashboardRoute());
  }

  resetValues() {
    _isLoading = false;
    pinValid = false;
    ErrorMessage = '';
    selectedBillUserType = BillUserType.Self.index;
    chargeAmount = 0;
    walletBanance = 0;
    userPinInput = null;
    recipientPhoneNumberController.text = '';
    amountTextController.text = '';
    nidNumberTextController.text = '';
  }

  fetchCharge() async {
    update();
    _isLoading = true;
    Response response = await billPayRepo.getPaymentChange(
        transactionType: getTrnsFeeType(int.parse(Get.parameters['trnsType'])),
        toUserNumber: recipientPhoneNumberController.text,
        amount: double.parse(amountTextController.text));
    if (response.statusCode != 200) {
      ErrorMessage = 'something_went_wrong'.tr;
    } else {
      chargeAmount = double.parse(response.body["chargeAmount"]);
      print(response.body);
    }
    _isLoading = false;
    update();
  }

  Future<ResponseModel> checkBalanceAndFetchCharges() async {
    update();
    _isLoading = true;
    List<Response> responses = await Future.wait([
      billPayRepo.balanceCheck(),
      billPayRepo.getPaymentChange(
          transactionType: "DP", toUserNumber: '01727262490', amount: 200.00)
    ]);
    if (responses.any((element) => element.statusCode != 200)) {
      ErrorMessage = 'something_went_wrong'.tr;
    } else {
      walletBanance = double.parse(responses[0].body["currentBalance"]);
      chargeAmount = double.parse(responses[1].body["chargeAmount"]);
      print(responses[1].body);
    }
    _isLoading = false;
    update();
  }

  fetchCompanies(int trnsType) {
    if (trnsType == TrnsType.Institution.index) {
      return fetchInstitutions();
    }
  }

  Future<Response> fetchInstitutions() async {
    Response response = await billPayRepo.getBillInstitutions();
    return response;
  }

  Future<ResponseModel> fetchBalance() async {
    update();
    _isLoading = true;
    Response response = await billPayRepo.balanceCheck();
    if (response.statusCode != 200) {
      ErrorMessage = 'something_went_wrong'.tr;
    } else {
      walletBanance = double.parse(
          double.parse(response.body["currentBalance"]).toStringAsFixed(2));
      print(response.body);
    }
    _isLoading = false;
    update();
  }

  void _fetchNidServices() async {
    _isLoading = true;
    update();
    Response response = await billPayRepo.getNidServicesList();
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      _nidServices = List<NidServiceModel>.from(
          response.body.map((e) => NidServiceModel.fromJson(e)).toList());
    } else {
      ErrorMessage = 'something_went_wrong'.tr;
    }

    _isLoading = false;
    update();
  }

  setBillType(int type) {
    _billType = type;
    if (_billType == TrnsType.NIDFees.index) _fetchNidServices();
  }

  void updateSelectedBillUserType(value) {
    selectedBillUserType = value;
    if (selectedBillUserType == BillUserType.Self.index) {
      recipientPhoneNumberController.text = "01727262490";
    } else {
      recipientPhoneNumberController.text = "";
      f1.requestFocus();
    }
    update();

    print(formKey.currentState.fields);
    // if (selectedBillUserType == BillUserType.Other.index)
    //   formKey.currentState.fields['notificationNumber'].requestFocus();
  }

  void updateCorrectionType(int value) {
    selectedCorrectionType =
        _nidServices.firstWhere((element) => element.id == value);
  }

  transactionSubmit(that, int trnsType) {
    if (trnsType == TrnsType.NIDFees.index) {
      nidFeesSubmit(that);
    } else {
      cashinSubmit(that);
    }
  }

  void cashinSubmit(TrnsSubmitScreen that) async {
    _isLoading = true;
    that.getProcessingDialog();
    update();
    await checkBalanceAndFetchCharges();
    Response response = await billPayRepo.cashinSubmit(
        amount: double.parse(amountTextController.text),
        recipientNumber: recipientPhoneNumberController.text,
        pin: base64.encode(utf8.encode(userPinInput)));
    Get.back();
    if (response.statusCode == 200) {
      var trxId = response.body['message'].toString().split('TxID:')[1].trim();
      chargeAmount = double.parse(response.body['message']
          .toString()
          .split('Received TK.')[1]
          .split('. Paid')[0]);

      var payload = {'trxId': trxId, 'charge': chargeAmount};
      await fetchBalance();
      that.getSuccessDialog(this, payload);
    } else {
      that.getErrorDialog(this, response.body['message']);
      ErrorMessage = 'something_went_wrong'.tr;
    }

    _isLoading = false;

    update();
  }

  void nidFeesSubmit(TrnsSubmitScreen that) async {
    _isLoading = true;
    that.getProcessingDialog();
    update();
    await checkBalanceAndFetchCharges();
    Response response = await billPayRepo.nidFeePayment(
        nidNo: nidNumberTextController.text,
        correctionType: selectedCorrectionType.description,
        notificationNumber: recipientPhoneNumberController.text,
        pin: userPinInput);
    ResponseModel responseModel;
    Get.back();
    if (response.statusCode == 200) {
      await checkBalanceAndFetchCharges();
      that.getSuccessDialog(this, {});
    } else {
      that.getErrorDialog(this, response.body['message']);
      ErrorMessage = 'something_went_wrong'.tr;
    }

    _isLoading = false;

    update();
  }

  void gotoNextScreen() {
    if (formKey.currentState != null && formKey.currentState.validate()) {
      if (Get.parameters['trnsType'] == TrnsType.NIDFees.index.toString()) {
        if (selectedBillUserType == BillUserType.Self.index) {
          recipientPhoneNumberController.text = billPayRepo.getUserMobile();
        }
        Get.toNamed(RouteHelper.getTrnsInfoConfirmationScreen(
            int.parse(Get.parameters['trnsType'])));
      } else {
        checkUserStatus();
        // Get.toNamed(RouteHelper.getTrnsAmountInputScreen(
        //     int.parse(Get.parameters['trnsType'])));
      }
    }
  }

  Future<ResponseModel> checkUserStatus() async {
    _isLoading = true;
    update();
    Response response = await billPayRepo.checkUserStatus(
        recipientPhoneNumberController.text, '');
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      if (response.body["userStatus"] == false)
        showCustomSnackBar("user_not_found".tr);
      else {
        _isLoading = false;
        update();
        Get.toNamed(RouteHelper.getTrnsAmountInputScreen(
            int.parse(Get.parameters['trnsType'])));
      }
    } else {
      showCustomSnackBar("user_not_found".tr);
    }
    _isLoading = false;
    update();
    return responseModel;
  }
}

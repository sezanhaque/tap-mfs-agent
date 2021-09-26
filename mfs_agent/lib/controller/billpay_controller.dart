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
    // fetchBalance();
    // checkBalanceAndFetchCharges();
  }

  TrnsController({@required this.billPayRepo});
  final formKey = GlobalKey<FormBuilderState>();
  List<NidServiceModel> _nidServices;
  InstitutionModel selectedInstitution;
  int noOfMonths;
  bool _isLoading = false;
  bool pinValid = false;
  String ErrorMessage = "";
  int selectedBillUserType = BillUserType.Self.index;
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
  List<InstitutionModel> institutions = [];

  bool get isLoading => _isLoading;
  set isLoading(bool val) {
    _isLoading = val;
  }

  getInstitutionChunks() {
    var institutionsChunks = [];
    for (var i = 0; i < institutions.length; i += 3) {
      institutionsChunks.add(institutions.sublist(
          i, i + 3 > institutions.length ? institutions.length : i + 3));
    }
    if (institutionsChunks[institutionsChunks.length - 1].length < 3) {
      var nulls = List.generate(
          3 - institutionsChunks[institutionsChunks.length - 1].length,
          (index) => null);
      institutionsChunks[institutionsChunks.length - 1].addAll(nulls);
    }
    return institutionsChunks;
  }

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
      ErrorMessage = '';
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
      ErrorMessage = '';
      walletBanance = double.parse(responses[0].body["currentBalance"]);
      chargeAmount = double.parse(responses[1].body["chargeAmount"]);
      print(responses[1].body);
    }
    _isLoading = false;
    update();
  }

  fetchCompanies(int trnsType) {
    if (trnsType == TrnsType.Institution.index) {
      return institutions.length > 0 ? institutions : fetchInstitutions();
    }
  }

  Future<List<InstitutionModel>> fetchInstitutions() async {
    isLoading = true;
    update();
    Response response = await billPayRepo.getBillInstitutions();
    if (response.statusCode == 200) {
      ErrorMessage = '';
      institutions = List<InstitutionModel>.from(
          response.body.map((e) => InstitutionModel.fromJson(e)).toList());
    } else {
      ErrorMessage = 'Something went wrong';
    }
    isLoading = false;
    update();
    return institutions;
  }

  Future<ResponseModel> fetchBalance() async {
    walletBanance = 0.00;
    if (!_isLoading) {
      _isLoading = true;
      update();
    }

    Response response = await billPayRepo.balanceCheck();
    if (response.statusCode != 200) {
      ErrorMessage = 'something_went_wrong'.tr;
    } else {
      ErrorMessage = '';
      walletBanance = double.parse(
          double.parse(response.body["currentBalance"]).toStringAsFixed(2));
      print(response.body);
    }
    _isLoading = false;
    update();
  }

  void fetchNidServices() async {
    if (!_isLoading) {
      _isLoading = true;
      update();
    }
    Response response = await billPayRepo.getNidServicesList();
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      ErrorMessage = '';
      _nidServices = List<NidServiceModel>.from(
          response.body.map((e) => NidServiceModel.fromJson(e)).toList());
    } else {
      ErrorMessage = 'something_went_wrong'.tr;
    }

    _isLoading = false;
    update();
  }

  void updateSelectedBillUserType(value) {
    selectedBillUserType = value;
    if (selectedBillUserType == BillUserType.Self.index) {
      recipientPhoneNumberController.text = "01727262490";
    } else {
      recipientPhoneNumberController.text = "";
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
    pinValid = false;
    if (trnsType == TrnsType.NIDFees.index) {
      nidFeesSubmit(that);
    } else if (trnsType == TrnsType.CashIn.index) {
      cashinSubmit(that);
    } else if (trnsType == TrnsType.Institution.index) {
      institutionFeeSubmit(that);
    }
  }

  void institutionFeeSubmit(TrnsSubmitScreen that) async {
    _isLoading = true;
    that.getProcessingDialog();
    update();
    // await checkBalanceAndFetchCharges();
    Response response = await billPayRepo.institutionPaymentSubmit(
        regNo: recipientPhoneNumberController.text,
        numberOfMonth: noOfMonths.toString(),
        shortName: recipientShortName.text,
        institutionCode: selectedInstitution.code,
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
    } else if (response.statusCode == 400) {
      that.getErrorDialog(this, response.body['message']);
      // ErrorMessage = 'something_went_wrong'.tr;
    } else {
      that.getErrorDialog(
          this, 'Something went wrong. Please try again later.');
    }

    _isLoading = false;

    update();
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
      var chargeAmount = double.parse(response.body['message']
          .toString()
          .split('Received TK.')[1]
          .split('. Paid')[0]);

      var payload = {'trxId': trxId, 'charge': chargeAmount};
      await fetchBalance();
      that.getSuccessDialog(this, payload);
    } else if (response.statusCode == 400) {
      that.getErrorDialog(this, response.body['message']);
      // ErrorMessage = 'something_went_wrong'.tr;
    } else {
      that.getErrorDialog(
          this, 'Something went wrong. Please try again later.');
    }

    _isLoading = false;

    update();
  }

  void nidFeesSubmit(TrnsSubmitScreen that) async {
    _isLoading = true;
    that.getProcessingDialog();
    update();
    // await checkBalanceAndFetchCharges();
    Response response = await billPayRepo.nidFeePayment(
        nidNo: nidNumberTextController.text,
        correctionType: selectedCorrectionType.description,
        notificationNumber: recipientPhoneNumberController.text,
        pin: base64.encode(utf8.encode(userPinInput)));
    Get.back();
    if (response.statusCode == 200) {
      // await checkBalanceAndFetchCharges();
      that.getSuccessDialog(this, {});
    } else if (response.statusCode == 400) {
      that.getErrorDialog(this, response.body['message']);
      // ErrorMessage = 'something_went_wrong'.tr;
    } else {
      that.getErrorDialog(
          this, 'Something went wrong. Please try again later.');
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
      } else if (Get.parameters['trnsType'] ==
          TrnsType.CashIn.index.toString()) {
        checkUserStatus();
        // Get.toNamed(RouteHelper.getTrnsAmountInputScreen(
        //     int.parse(Get.parameters['trnsType'])));
      } else if (Get.parameters['trnsType'] ==
          TrnsType.Institution.index.toString()) {
        Get.toNamed(RouteHelper.getTrnsSubmitScreen(
            int.parse(Get.parameters['trnsType'])));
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

  void resetCompanyValues() {
    ErrorMessage = '';
    recipientPhoneNumberController.text = '';
    recipientShortName.text = '';
    noOfMonths = 1;
  }

  void nextPageFromCompanies() {
    isLoading = false;
    resetCompanyValues();
    Get.toNamed(RouteHelper.getTrnsInfoInputScreen(
        int.parse(Get.parameters['trnsType'])));
  }

  void onTryAgainTap() {
    resetValues();
    Get.back();
    var trnsType = int.parse(Get.parameters['trnsType']);
    if (trnsType == TrnsType.NIDFees.index) {
      Get.offAllNamed(RouteHelper.getTrnsInfoInputScreen(trnsType),
          predicate: (route) {
        return (route.settings.name ==
            RouteHelper.getBillpayMainScreeenRoute());
      });
    } else if (trnsType == TrnsType.CashIn.index) {
      Get.offAllNamed(RouteHelper.getTrnsInfoInputScreen(trnsType),
          predicate: (route) {
        return (route.settings.name == RouteHelper.getDashboardRoute());
      });
    } else if (trnsType == TrnsType.Institution.index) {
      Get.offAllNamed(RouteHelper.getTrnsInfoInputScreen(trnsType),
          predicate: (route) {
        return (route.settings.name ==
            RouteHelper.getBillpayMainScreeenRoute());
      });
    }
  }
}

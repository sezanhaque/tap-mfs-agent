import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/data/model/response/nid_service_model.dart';
import 'package:mfs_agent/data/model/response/response_model.dart';
import 'package:mfs_agent/data/repository/billspay_repo.dart';
import 'package:mfs_agent/data/repository/home_repo.dart';
import 'package:mfs_agent/data/repository/user_status_repo.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/view/commonComponents/custom_snackbar.dart';
import 'package:mfs_agent/view/screens/transactions/trns_helper.dart';
import 'package:mfs_agent/view/screens/transactions/trns_submit_screen.dart';

class TrnsController extends GetxController implements GetxService {
  final BillPayRepo billPayRepo;
  final UserStatusRepo userStatusRepo;

  @override
  void onInit() {
    print('HomePageController initialized $_billType');
  }

  TrnsController(
      {@required this.userStatusRepo,
      @required this.billPayRepo,
      @required this.homeRepo});

  final formKey = GlobalKey<FormBuilderState>();
  List<NidServiceModel> _nidServices;
  bool _isLoading = false;
  bool pinValid = false;
  String ErrorMessage = "";
  int selectedBillUserType = BillUserType.Self.index;
  FocusNode f1 = FocusNode();
  double chargeAmount = 0;
  double walletBanance = 0;
  final HomeRepo homeRepo;

  String userPinInput;
  int _billType;
  NidServiceModel selectedCorrectionType;
  TextEditingController notificationTextController =
      new TextEditingController(text: "");
  TextEditingController ammountTextController =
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

  Map cashinModel = {
    'recipientNumber': '',
    'amount': 0,
  };
  Future<ResponseModel> checkBalanceAndFetchCharges() async {
    update();
    _isLoading = true;
    List<Response> responses = await Future.wait([
      homeRepo.balanceCheck(),
      billPayRepo.getPaymentChange(
          transactionType: "NID",
          toUserNumber: notificationTextController.text,
          amount: double.parse(ammountTextController.text))
    ]);
    if (responses.any((element) => element.statusCode != 200)) {
      ErrorMessage = 'Something Went Wrong.';
    } else {
      walletBanance = double.parse(responses[0].body["currentBalance"]);
      chargeAmount = double.parse(responses[1].body["chargeAmount"]);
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
      ErrorMessage = 'Something went wrong.';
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
      notificationTextController.text = "01727262490";
    } else {
      notificationTextController.text = "";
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
      CashinSubmit(that);
    }
  }

  void CashinSubmit(TrnsSubmitScreen that) async {
    _isLoading = true;
    that.getProcessingDialog();
    update();
    await checkBalanceAndFetchCharges();
    Response response = await billPayRepo.cashinSubmit(
        amount: double.parse(ammountTextController.text),
        recipientNumber: notificationTextController.text,
        pin: base64.encode(utf8.encode(userPinInput)));
    Get.back();
    if (response.statusCode == 200) {
      that.getSuccessDialog(this);
    } else {
      that.getErrorDialog(this);
      ErrorMessage = 'Something went wrong.';
    }

    _isLoading = false;

    update();
  }

  void nidFeesSubmit(TrnsSubmitScreen that) async {
    _isLoading = true;
    that.getProcessingDialog();
    update();
    Response response = await billPayRepo.nidFeePayment(
        nidNo: nidNumberTextController.text,
        correctionType: selectedCorrectionType.description,
        notificationNumber: notificationTextController.text,
        pin: userPinInput);
    ResponseModel responseModel;
    Get.back();
    if (response.statusCode == 200) {
      that.getSuccessDialog(this);
    } else {
      that.getErrorDialog(this);
      ErrorMessage = 'Something went wrong.';
    }

    _isLoading = false;

    update();
  }

  void gotoNextScreen() {
    if (Get.parameters['trnsType'] == TrnsType.NIDFees.index) {
      if (selectedBillUserType == BillUserType.Self.index) {
        notificationTextController.text = billPayRepo.getUserMobile();
      }
      Get.toNamed(RouteHelper.getTrnsInfoConfirmationScreen());
    } else {
      checkUserStatus();
      // Get.toNamed(RouteHelper.getTrnsAmountInputScreen(
      //     int.parse(Get.parameters['trnsType'])));
    }
  }

  Future<ResponseModel> checkUserStatus() async {
    _isLoading = true;
    update();
    Response response = await userStatusRepo.checkUserStatus(
        notificationTextController.text, '');
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      if (response.body["userStatus"] == "NOTFOUND")
        showCustomSnackBar("User not found.");
      else {
        _isLoading = false;
        update();
        Get.toNamed(RouteHelper.getTrnsAmountInputScreen(
            int.parse(Get.parameters['trnsType'])));
      }
    } else {
      showCustomSnackBar("User not found.");
    }
    _isLoading = false;
    update();
    return responseModel;
  }
}

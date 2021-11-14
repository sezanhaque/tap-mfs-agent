import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/data/model/body/dpdc_postpaid_body.dart';
import 'package:mfs_agent/data/model/response/nid_service_model.dart';
import 'package:mfs_agent/data/model/response/response_model.dart';
import 'package:mfs_agent/data/repository/trns_repo.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/models/companyModel.dart';
import 'package:mfs_agent/models/fees_and_charges_model.dart';
import 'package:mfs_agent/models/utilityModel.dart';
import 'package:mfs_agent/util/dimensions.dart';
import 'package:mfs_agent/view/commonComponents/custom_dialog.dart';
import 'package:mfs_agent/view/screens/transactions/trns_helper.dart';
import 'package:mfs_agent/view/screens/transactions/trns_submit_screen.dart';

class TrnsController extends GetxController implements GetxService {
  final TrnsRepo trnsRepo;

  TrnsController({@required this.trnsRepo});
  List<NidServiceModel> _nidServices;
  List<UtilityModel> utilities = [];
  UtilityModel selectedUtility;
  CompanyModel selectedCompany;
  int noOfMonths;
  bool pinValid = false;
  int selectedBillUserType = BillUserType.Self.index;
  double chargeAmount = 0;
  double walletBalance = 0;

  NidServiceModel selectedCorrectionType;
  GlobalKey<FormBuilderState> formKey = GlobalKey<FormBuilderState>();
  String descoBreakdown = '';
  TextEditingController recipientPhoneNumberController =
      new TextEditingController(text: "");
  TextEditingController billingMonthController =
      new TextEditingController(text: "");
  // TextEditingController pinCodeController = new TextEditingController(text: "");
  TextEditingController policyNumberController =
      new TextEditingController(text: "");
  TextEditingController recipientShortName =
      new TextEditingController(text: "");
  TextEditingController amountTextController =
      new TextEditingController(text: "");
  TextEditingController nidNumberTextController =
      new TextEditingController(text: "");

  TextEditingController customerNumberController =
      new TextEditingController(text: "");
  TextEditingController locationCodeController =
      new TextEditingController(text: "");
  List<CompanyModel> companies = [];
  // List<InsuranceCompanyModel> insuranceCompanies = [];
  DPDCPostPaidBody dpdcPostPaidBody;

  // getCompanyChunks(int companyType) {
  //   if (companyType == TrnsType.Institution.index) {
  //     return getInstitutionChunks(institutions);
  //   } else {
  //     return getInstitutionChunks(insuranceCompanies);
  //   }
  // }
  double trnsAmount = 0.0;

  getChunks(data) {
    var chunks = [];
    for (var i = 0; i < data.length; i += 3) {
      chunks.add(data.sublist(i, i + 3 > data.length ? data.length : i + 3));
    }
    if (chunks.length > 0 && chunks[chunks.length - 1].length < 3) {
      var nulls =
          List.generate(3 - chunks[chunks.length - 1].length, (index) => null);
      chunks[chunks.length - 1].addAll(nulls);
    }
    return chunks;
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

  //
  // fetchCharge() async {
  //   isLoading = true;
  //   Response response = await trnsRepo.getPaymentCharge(
  //       transactionType: getTrnsFeeType(int.parse(Get.parameters['trnsType'])),
  //       toUserNumber: recipientPhoneNumberController.text,
  //       amount: double.parse(amountTextController.text));
  //   if (response.statusCode != 200) {
  //     ErrorMessage = 'something_went_wrong'.tr;
  //   } else {
  //     ErrorMessage = '';
  //     chargeAmount = double.parse(response.body["chargeAmount"]);
  //     print(response.body);
  //   }
  //   _isLoading = false;
  //   update();
  // }

  Future<ResponseModel> checkBalanceAndFetchCharges(
      {setLoading = true, screen}) async {
    String transactionType = '';
    // if ((int.parse(Get.parameters['trnsType']) == TrnsType.NIDFees.index)) {
    //   transactionType = 'NID';
    // } else
    if ((int.parse(Get.parameters['trnsType']) == TrnsType.CashIn.index)) {
      transactionType = 'DP';
    }
    // else if ((int.parse(Get.parameters['trnsType']) ==
    //     TrnsType.Insurance.index)) {
    //   transactionType = 'NID';
    // }
    else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DPDCPostPaid.index)) {
      transactionType = 'DPDC';
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DESCOPrePaid.index)) {
      transactionType = 'DESPR';
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DESCOPostPaid.index)) {
      transactionType = 'DESCO';
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.B2BREFUND.index)) {
      transactionType = 'PAY';
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.Insurance.index)) {
      transactionType = selectedCompany.code;
    }
    // else if ((int.parse(Get.parameters['trnsType']) ==
    //     TrnsType.Insurance.index)) {
    //   transactionType = selectedCompany.code;
    // }
    var actions = [trnsRepo.balanceCheck()];
    if (transactionType != '') {
      actions.add(fetchFeesAndCharges(transactionType));
    }
    List<Response> responses = await Future.wait(actions);
    if (responses.any((element) => element.statusCode != 200)) {
    } else {
      walletBalance = double.parse(responses[0].body["currentBalance"]);
      if (responses.length > 1 && screen != null)
        screen.feesAndCharges =
            new FeesAndChargesModel.fromJson(responses[1].body);

      // chargeAmount = double.parse(responses[1].body["chargeAmount"]);
      chargeAmount = 2.0;
    }
    update();
  }

  fetchCompanies(int trnsType) {
    if (trnsType == TrnsType.Institution.index) {
      return fetchInstitutions();
    } else if (trnsType == TrnsType.Insurance.index) {
      return fetchInsuranceCompanies();
    } else if (trnsType == TrnsType.Utilities.index) {
      return fetchUtilities();
    }
  }

  Future<List<UtilityModel>> fetchUtilities() async {
    Response response = await trnsRepo.getUtilities();
    if (response.statusCode == 200) {
      utilities = List<UtilityModel>.from(
          response.body.map((e) => UtilityModel.fromJson(e)).toList());
    }
    update();
    return utilities;
  }

  Future<List<CompanyModel>> fetchInstitutions() async {
    Response response = await trnsRepo.getBillInstitutions();
    if (response.statusCode == 200) {
      companies = List<CompanyModel>.from(
          response.body.map((e) => CompanyModel.fromJson(e)).toList());
    } else {
      showMessageDialog(
          isError: true,
          isDismissible: true,
          onClose: () {},
          bodyContent:
              Text(response.body['message'], textAlign: TextAlign.center),
          footerContent: Text(
            'back'.tr,
            style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
          ),
          footerBgColor: ErrorColor,
          footerWidgetOnTap: () {
            Get.back();
            Get.back();
          });
    }
    update();
    return companies;
  }

  Future<List<CompanyModel>> fetchInsuranceCompanies() async {
    Response response = await trnsRepo.getInsuranceCompanies();
    if (response.statusCode == 200) {
      companies = List<CompanyModel>.from(
          response.body.map((e) => CompanyModel.fromJson(e)).toList());
    } else {
      showMessageDialog(
          isError: true,
          isDismissible: true,
          onClose: () {},
          bodyContent:
              Text(response.body['message'], textAlign: TextAlign.center),
          footerContent: Text(
            'back'.tr,
            style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
          ),
          footerBgColor: ErrorColor,
          footerWidgetOnTap: () {
            Get.back();
            Get.back();
          });
    }
    update();
    return companies;
  }

  void setBalanceFromResponse(response) {
    walletBalance = double.parse(
        double.parse(response.body["currentBalance"]).toStringAsFixed(2));
  }

  Future<Response> fetchConfigData() {
    return trnsRepo.fetchConfigData();
  }

  Future<Response> fetchFeesAndCharges(code) {
    return trnsRepo.fetchFeesAndCharges(
        ToUserNumber: recipientPhoneNumberController.text,
        TransactionType: code,
        Amount: amountTextController.text == ''
            ? null
            : double.parse(amountTextController.text));
  }

  Future<ResponseModel> initializeAmountInputScreen() async {
    amountTextController.text = '';
    var trnsType = int.parse(Get.parameters['trnsType']);
    var actions = [trnsRepo.balanceCheck()];
    if (trnsType == TrnsType.B2BREFUND.index) {
      recipientPhoneNumberController.text = '';
      actions.add(trnsRepo.fetchDSONumber());
    }
    Future.wait(actions).then((responses) {
      setBalanceFromResponse(responses[0]);
      if (trnsType == TrnsType.B2BREFUND.index) {
        if (responses[1].body != null &&
            responses[1].body?.containsKey('dsrNumber')) {
          recipientPhoneNumberController.text = responses[1].body['dsrNumber'];
        } else {
          showMessageDialog(
              // onClose: () => backToHome(),
              isError: true,
              bodyContent: Text(
                'dso_error_text'.tr,
                textAlign: TextAlign.center,
              ),
              footerContent: Text(
                'home'.tr,
                style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
              ),
              footerBgColor: ErrorColor
              // footerWidgetOnTap: () => backToHome()
              );
        }
      }
      update();
    }).catchError((err) {
      showMessageDialog(
        // onClose: () => backToHome(),
        isError: true,
        bodyContent: Text(
          'something_went_wrong'.tr,
          textAlign: TextAlign.center,
        ),
        footerContent: Text(
          'home'.tr,
          style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
        ),
        footerBgColor: ErrorColor,
        // footerWidgetOnTap: () => backToHome()
      );
      update();
    });
  }

  Future<ResponseModel> fetchBalance() async {
    walletBalance = 0.00;
    Response response = await trnsRepo.balanceCheck();
    if (response.statusCode != 200) {
    } else {
      walletBalance = double.parse(
          double.parse(response.body["currentBalance"]).toStringAsFixed(2));
      print(response.body);
    }
    update();
  }

  Future<Response> fetchDescoPrepaidBreakdown() async {
    return trnsRepo.descoPrepaidConfirmBreakdown(
        customerNumberController.text, amountTextController.text);
  }

  void fetchDescoPrepaidConfirmationBreakdown() async {
    trnsRepo
        .descoPrepaidConfirmBreakdown(
            customerNumberController.text, amountTextController.text)
        .then((response) {
      if (response.statusCode == 200) {
        descoBreakdown = response.body['message'];
      } else {
        showMessageDialog(
            isError: true,
            isDismissible: true,
            onClose: () {},
            bodyContent:
                Text(response.body['message'], textAlign: TextAlign.center),
            footerContent: Text(
              'back'.tr,
              style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
            ),
            footerBgColor: ErrorColor,
            footerWidgetOnTap: () => Get.back());
      }
      update();
    }).catchError((err) {
      showMessageDialog(
          isError: true,
          isDismissible: true,
          bodyContent:
              Text('something_went_wrong'.tr, textAlign: TextAlign.center),
          footerContent: Text(
            'back'.tr,
            style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
          ),
          footerBgColor: ErrorColor,
          footerWidgetOnTap: () => Get.back());
      update();
    });
  }

  void fetchNidServices() async {
    Response response = await trnsRepo.getNidServicesList();
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      _nidServices = List<NidServiceModel>.from(
          response.body.map((e) => NidServiceModel.fromJson(e)).toList());
    } else {}

    update();
  }

  void updateSelectedBillUserType(value) {
    selectedBillUserType = value;
    if (selectedBillUserType != BillUserType.Self.index) {
      recipientPhoneNumberController.text = "";
    }
    update();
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
    } else if (trnsType == TrnsType.Insurance.index) {
      insuranceFeeSubmit(that);
    } else if (trnsType == TrnsType.B2BREFUND.index) {
      b2bRefundSubmit(that);
    } else if (trnsType == TrnsType.DESCOPostPaid.index) {
      descoPostPaidSubmit(that);
    } else if (trnsType == TrnsType.DESCOPrePaid.index) {
      descoPrePaidSubmit(that);
    } else if (trnsType == TrnsType.DPDCPostPaid.index) {
      dpdcPostpaidSubmit(that);
    }
  }

  void institutionFeeSubmit(TrnsSubmitScreen that) async {
    // _isLoading = true;
    that.getProcessingDialog();
    update();
    // await checkBalanceAndFetchCharges();
    Response response = await trnsRepo.institutionPaymentSubmit(
        regNo: recipientPhoneNumberController.text,
        numberOfMonth: noOfMonths.toString(),
        shortName: recipientShortName.text,
        institutionCode: selectedCompany.code,
        pin: base64.encode(utf8.encode(that.pinCodeController.text)));

    if (response.statusCode == 200) {
      var trxId = response.body['message'].toString().split('TxID#')[1].trim();
      // chargeAmount = double.parse(response.body['message']
      //     .toString()
      //     .split('Received TK.')[1]
      //     .split('. Paid')[0]);
      chargeAmount = 2.0;

      var payload = {
        'trxId': trxId,
        'charge': chargeAmount,
        'message': response.body['message']
      };

      await fetchBalance();
      Get.back();
      that.getSuccessDialog(this, payload);
    } else if (response.statusCode == 400) {
      Get.back();
      that.getErrorDialog(this, response.body['message']);
      // ErrorMessage = 'something_went_wrong'.tr;
    } else {
      Get.back();
      that.getErrorDialog(
          this, 'Something went wrong. Please try again later.');
    }

    update();
  }

  void insuranceFeeSubmit(TrnsSubmitScreen that) async {
    // _isLoading = true;
    that.getProcessingDialog();
    update();
    // await checkBalanceAndFetchCharges();
    Response response = await trnsRepo.insurancePaymentSubmit(
        policyNo: policyNumberController.text,
        amount: double.parse(amountTextController.text),
        code: selectedCompany.code,
        notificationNumber: recipientPhoneNumberController.text,
        pin: base64.encode(utf8.encode(that.pinCodeController.text)));

    if (response.statusCode == 200) {
      var trxId = response.body['message'].toString().split('TxID:')[1].trim();
      // chargeAmount = double.parse(response.body['message']
      //     .toString()
      //     .split('Received TK.')[1]
      //     .split('. Paid')[0]);

      var payload = {'trxId': trxId, 'charge': 0};
      await fetchBalance();
      Get.back();
      that.getSuccessDialog(this, payload);
    } else if (response.statusCode == 400) {
      Get.back();
      that.getErrorDialog(this, response.body['message']);
      // ErrorMessage = 'something_went_wrong'.tr;
    } else {
      Get.back();
      that.getErrorDialog(
          this, 'Something went wrong. Please try again later.');
    }

    update();
  }

  void descoPostPaidSubmit(TrnsSubmitScreen that) async {
    // _isLoading = true;
    that.getProcessingDialog();
    update();
    // await checkBalanceAndFetchCharges();
    Response response = await trnsRepo.descoPostpaidSubmit(
        notificationNumber: recipientPhoneNumberController.text,
        billNumber: customerNumberController.text,
        pin: base64.encode(utf8.encode(that.pinCodeController.text)));

    if (response.statusCode == 200) {
      var trxId = response.body['message'].toString().split('TxID#')[1].trim();
      Get.back();
      var payload = {'trxId': trxId, 'charge': 0};
      that.getSuccessDialog(this, payload);
      // showSuccessDialogWithoutInfo(desc, this);
    } else if (response.statusCode == 400) {
      Get.back();
      that.getErrorDialog(this, response.body['message']);
      // ErrorMessage = 'something_went_wrong'.tr;
    } else {
      Get.back();
      that.getErrorDialog(
          this, 'Something went wrong. Please try again later.');
    }

    update();
  }

  void descoPrePaidSubmit(TrnsSubmitScreen that) async {
    // _isLoading = true;
    that.getProcessingDialog();
    update();
    // await checkBalanceAndFetchCharges();
    Response response = await trnsRepo.descoPrepaidSubmit(
        notificationNumber: recipientPhoneNumberController.text,
        billNumber: customerNumberController.text,
        amount: amountTextController.text,
        pin: base64.encode(utf8.encode(that.pinCodeController.text)));

    if (response.statusCode == 200) {
      var trxId = response.body['message'].toString().split('TxID#')[1].trim();

      var payload = {'trxId': trxId, 'charge': 0};
      Get.back();
      that.getSuccessDialog(this, payload);
      // showSuccessDialogWithoutInfo(desc, this);
    } else if (response.statusCode == 400) {
      Get.back();
      that.getErrorDialog(this, response.body['message']);
      // ErrorMessage = 'something_went_wrong'.tr;
    } else {
      Get.back();
      that.getErrorDialog(
          this, 'Something went wrong. Please try again later.');
    }

    update();
  }

  void dpdcPostpaidSubmit(TrnsSubmitScreen that) async {
    // _isLoading = true;
    that.getProcessingDialog();
    update();

    Response response = await trnsRepo.dpdcPostpaidSubmit(
        notificationNumber: recipientPhoneNumberController.text,
        accountNumber: customerNumberController.text,
        locationCode: locationCodeController.text,
        billMonth: billingMonthController.text,
        pin: base64.encode(utf8.encode(that.pinCodeController.text)));

    if (response.statusCode == 200) {
      var trxId = response.body['message'].toString().split('TxID:')[1].trim();

      var payload = {'trxId': trxId, 'charge': 0};
      Get.back();
      that.getSuccessDialog(this, payload);
      // showSuccessDialogWithoutInfo(desc, this);
    } else if (response.statusCode == 400) {
      Get.back();
      that.getErrorDialog(this, response.body['message']);
      // ErrorMessage = 'something_went_wrong'.tr;
    } else {
      Get.back();
      that.getErrorDialog(
          this, 'Something went wrong. Please try again later.');
    }

    update();
  }

  void b2bRefundSubmit(TrnsSubmitScreen that) async {
    // _isLoading = true;
    that.getProcessingDialog();
    update();
    // await checkBalanceAndFetchCharges();
    Response response = await trnsRepo.b2bRefundSubmit(
        amount: double.parse(amountTextController.text),
        recipientNumber: recipientPhoneNumberController.text,
        pin: base64.encode(utf8.encode(that.pinCodeController.text)));

    if (response.statusCode == 200) {
      var trxId = response.body['message'].toString().split('TxID#')[1].trim();

      var payload = {'trxId': trxId, 'charge': 0};
      Get.back();
      that.getSuccessDialog(this, payload);
      // showSuccessDialogWithoutInfo(desc, this);
    } else if (response.statusCode == 400) {
      Get.back();
      that.getErrorDialog(this, response.body['message']);
      // ErrorMessage = 'something_went_wrong'.tr;
    } else {
      Get.back();
      that.getErrorDialog(
          this, 'Something went wrong. Please try again later.');
    }

    update();
  }

  void cashinSubmit(TrnsSubmitScreen that) async {
    // _isLoading = true;
    that.getProcessingDialog();
    update();
    // await checkBalanceAndFetchCharges(screen: that);
    Response response = await trnsRepo.cashinSubmit(
        amount: double.parse(amountTextController.text),
        recipientNumber: recipientPhoneNumberController.text,
        pin: base64.encode(utf8.encode(that.pinCodeController.text)));
    // {message: An amount of Tk. 1000.0 deposited from 8801812345238.Your current balance is Tk. 78197.0. Fees: Received TK. 0.41 Paid TK. 1000.0. TxID: 4602ff2b-d3b1-46af-85da-89ebcea00fd7}
    if (response.statusCode == 200) {
      var trxId = response.body['message'].toString().split('TxID:')[1].trim();

      var payload = {'trxId': trxId, 'charge': 0};
      await fetchBalance();
      Get.back();
      that.getSuccessDialog(this, payload);
    } else if (response.statusCode == 400) {
      Get.back();
      that.getErrorDialog(this, response.body['message']);
      // ErrorMessage = 'something_went_wrong'.tr;
    } else {
      Get.back();
      that.getErrorDialog(
          this, 'Something went wrong. Please try again later.');
    }

    update();
  }

  void nidFeesSubmit(TrnsSubmitScreen that) async {
    // _isLoading = true;
    that.getProcessingDialog();
    update();
    // await checkBalanceAndFetchCharges();
    Response response = await trnsRepo.nidFeePayment(
        nidNo: nidNumberTextController.text,
        correctionType: selectedCorrectionType.id,
        notificationNumber: recipientPhoneNumberController.text,
        pin: base64.encode(utf8.encode(that.pinCodeController.text)));

    if (response.statusCode == 200) {
      Get.back();
      // await checkBalanceAndFetchCharges();
      that.getSuccessDialog(this, {'message': response.body['message']});
    } else if (response.statusCode == 400) {
      Get.back();
      that.getErrorDialog(this, response.body['message']);
      // ErrorMessage = 'something_went_wrong'.tr;
    } else {
      Get.back();
      that.getErrorDialog(
          this, 'Something went wrong. Please try again later.');
    }

    update();
  }

  Future<Response> DPDCDueFetch(String locationCode,
      String customerMobileNumber, String recipientMobileNumber) async {
    DateTime now = DateTime.now();
    var newDate = new DateTime(now.year, now.month - 1, now.day);
    String parsedDateValue = newDate.year.toString();
    parsedDateValue += newDate.month.toString().length == 1
        ? '0' + newDate.month.toString()
        : newDate.month.toString();
    return await trnsRepo.DPDCDueFetch(locationCode, parsedDateValue,
        customerMobileNumber, recipientMobileNumber);
  }

  Future<Response> DESCOPostPaidDueCheck(String customerMobileNumber) async {
    return await trnsRepo.DESCOPostPaidDueCheck(customerMobileNumber);
  }

  Future<Response> checkUserStatus(phoneNumber) async {
    return await trnsRepo.checkUserStatus(phoneNumber, '');
  }

  void resetCompanyValues() {
    recipientPhoneNumberController.text = '';
    recipientShortName.text = '';
    noOfMonths = 1;
  }

  void nextPageFromCompanies() {
    resetCompanyValues();
    Get.toNamed(RouteHelper.getTrnsInfoInputScreen(
        int.parse(Get.parameters['trnsType'])));
  }

  void onTryAgainTap(pinCodeController) {
    // resetValues(pinCodeController: pinCodeController);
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
    } else if (trnsType == TrnsType.Institution.index ||
        trnsType == TrnsType.Insurance.index) {
      Get.offAllNamed(RouteHelper.getTrnsCompaniesScreen(trnsType),
          predicate: (route) {
        return (route.settings.name ==
            RouteHelper.getBillpayMainScreeenRoute());
      });
    }
  }

  String companyAppBarTitle() {
    if (selectedCompany != null) {
      if (selectedCompany.code == 'DESCO') {
        return 'DESCO (Postpaid)';
      } else if (selectedCompany.code == 'DESPR') {
        return 'DESCO (Prepaid)';
      }
      return selectedCompany.description;
    }
    return '';
  }
}

import 'dart:async';
import 'dart:convert';
import 'dart:ffi';

import 'package:agentapp/controller/statement_controller.dart';
import 'package:agentapp/data/model/body/dpdc_postpaid_body.dart';
import 'package:agentapp/data/model/response/bpdb_prepaid_receipt_model.dart';
import 'package:agentapp/data/model/response/dpdc_postpaid_receipt_model.dart';
import 'package:agentapp/data/model/response/dpdc_prepaid_receipt_model.dart';
import 'package:agentapp/data/model/response/nid_service_model.dart';
import 'package:agentapp/data/model/response/reb_postpaid_receipt_model.dart';
import 'package:agentapp/data/model/response/reb_prepaid_receipt_model.dart';
import 'package:agentapp/data/model/response/reb_prepaid_service_model.dart';
import 'package:agentapp/data/model/response/response_model.dart';
import 'package:agentapp/data/repository/trns_repo.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/Institute_Payment_Summary_Model.dart';
import 'package:agentapp/models/Institute_Preview_Payment_Model.dart';
import 'package:agentapp/models/bpdb_prepaid_fetch_model.dart';
import 'package:agentapp/models/companyModel.dart';
import 'package:agentapp/models/dpdc_fetch_model.dart';
import 'package:agentapp/models/fees_and_charges_model.dart';
import 'package:agentapp/models/fees_and_commission_model.dart';
import 'package:agentapp/models/institution_model.dart';
import 'package:agentapp/models/merchant_model.dart';
import 'package:agentapp/models/reb_postpaid_fetch_model.dart';
import 'package:agentapp/models/utilityModel.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/screens/transactions/reb_prepaid_screen.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:agentapp/view/screens/transactions/trns_submit_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:pdf/widgets.dart' as pw;
import 'package:shared_preferences/shared_preferences.dart';

class TrnsController extends GetxController implements GetxService {
  final TrnsRepo trnsRepo;
  final SharedPreferences sharedPreferences;

  TrnsController({@required this.sharedPreferences, @required this.trnsRepo});
  List<NidServiceModel> _nidServices;

  /// ____Ek Pay____
  String selectedEkPayBillType = "";
  String selectedEkPayBillerType = "";
  String ekPayTransactionId = "";
  String ekPayDueDate = "";
  TextEditingController ekPayMobileNumberController =
      TextEditingController(text: "");

  /// ____Ek Pay____

  List<REBPrepaidServiceModel> _rebServices;
  REBPrepaidReceiptModel _rebPrepaidReceiptModel;
  REBPrepaidReceiptModel get rebPrepaidReceiptModel => rebPrepaidReceiptModel;
  REBPOSTPAIDFETCHMODAL rebpostpaidfetchmodal;
  BPDBPRFetchModel bpdbprFetchModel;
  REBPostpaidReceiptModel _rebPostpaidReceiptModel;
  List<UtilityModel> utilities = [];
  UtilityModel selectedUtility;
  CompanyModel selectedCompany;

  InstitutePreviewPaymentModel institutePreviewPaymentModel;
  InstitutePaymentSummaryModel institutePaymentSummaryModel;

  String institutionBillMonth = "";
  Map<String, String> billMonths = {};
  int noOfMonths;
  bool _isLoading = false;
  bool _isNextLoading = false;
  bool pinValid = false;
  String ErrorMessage = "";
  int selectedBillUserType = BillUserType.Self.index;
  double chargeAmount = 0;
  double walletBalance = 0;
  TextEditingController searchTextController = TextEditingController(text: "");
  String customerName = "";
  String customerNumber = "";

  NidServiceModel selectedCorrectionType;
  String selectedPolicyType = null;
  int selectedBillMonth = null;
  int selectedBillYear = null;
  GlobalKey<FormBuilderState> formKey = GlobalKey<FormBuilderState>();
  String billBreakdown = '';
  String billType = '';
  String billTransactionId = '';
  String DPDCPostPaidBillMonth = '';
  String DPDCPostPaidtrxId = '';
  FeesAndCommissionModel BPDBFeesAndCommission = new FeesAndCommissionModel();
  FeesAndCommissionModel feesAndCommissionModel = new FeesAndCommissionModel();
  DPDCFetchModal dpdcFetchModal = new DPDCFetchModal();
  String lastDateOfPayment = "";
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
  bool isRefundDSR = true;
  TextEditingController customerNumberController =
      new TextEditingController(text: "");
  TextEditingController locationCodeController =
      new TextEditingController(text: "");
  List<CompanyModel> companies = [];
  List<CompanyModel> foundCompanies = [];
  List<REBPrepaidServiceModel> rebPrepaidServiceList = [];
  MerchantModel merchant = MerchantModel();
  TextEditingController merchantNameController =
      new TextEditingController(text: "");
  TextEditingController merchantPurposeInputController =
      TextEditingController(text: "1");
  bool merchantFormFieldError = false;
  // List<InsuranceCompanyModel> insuranceCompanies = [];
  DPDCPostPaidBody dpdcPostPaidBody;
  bool get isLoading => _isLoading;
  bool get isNextLoading => _isNextLoading;
  set isLoading(bool val) {
    if (val != _isLoading) {
      _isLoading = val;
    }
  }

  set isNextLoading(bool val) {
    if (val != _isNextLoading) {
      _isNextLoading = val;
    }
  }

  // getCompanyChunks(int companyType) {
  //   if (companyType == TrnsType.Institution.index) {
  //     return getInstitutionChunks(institutions);
  //   } else {
  //     return getInstitutionChunks(insuranceCompanies);
  //   }
  // }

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

  backToHome({TextEditingController pinCodeController = null}) {
    resetValues(pinCodeController: pinCodeController);
    Get.offAllNamed(RouteHelper.getDashboardRoute());
  }

  resetValues({TextEditingController pinCodeController = null}) {
    _isLoading = false;
    selectedPolicyType = null;
    _isNextLoading = false;
    policyNumberController.text = '';
    selectedBillMonth = null;
    selectedBillYear = null;
    pinValid = false;
    ErrorMessage = '';
    selectedBillUserType = BillUserType.Self.index;
    chargeAmount = 0;
    walletBalance = 0;
    if (pinCodeController != null) pinCodeController.text = '';
    recipientPhoneNumberController.text = '';
    billingMonthController.text = '';
    amountTextController.text = '';
    nidNumberTextController.text = '';
    selectedCorrectionType = null;
    customerNumberController.text = '';
    locationCodeController.text = '';
    merchantNameController.text = '';
    merchantPurposeInputController.text = '1';
    merchantFormFieldError = false;
    selectedEkPayBillType = "";
    selectedEkPayBillerType = "";
    ekPayTransactionId = "";
    ekPayMobileNumberController.text = "";
    DPDCPostPaidBillMonth = "";
    institutionBillMonth = "";
    billMonths = {};
    customerName = "";
    customerNumber = "";
    DPDCPostPaidtrxId = "";
    lastDateOfPayment = "";
    BPDBFeesAndCommission = null;
    feesAndCommissionModel = null;
    dpdcFetchModal = null;
    rebpostpaidfetchmodal = null;
    bpdbprFetchModel = null;
    _rebPostpaidReceiptModel = null;
    institutePreviewPaymentModel = null;
    institutePaymentSummaryModel = null;
    // _rebServices = [];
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
    if (!isLoading && setLoading) isLoading = true;
    String transactionType = '';
    // if ((int.parse(Get.parameters['trnsType']) == TrnsType.NIDFees.index)) {
    //   transactionType = 'NID';
    // } else
    if ((int.parse(Get.parameters['trnsType']) == TrnsType.CashIn.index)) {
      transactionType = 'DP';
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.NIDFees.index)) {
      transactionType = 'NID';
    }
    // else if ((int.parse(Get.parameters['trnsType']) ==
    //     TrnsType.DPDCPostPaid.index)) {
    //   transactionType = 'DPDC';
    // }
    else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DPDCPrePaid.index)) {
      transactionType = 'DPDCPR';
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DESCOPrePaid.index)) {
      transactionType = 'DESPR';
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DESCOPostPaid.index)) {
      transactionType = 'DESCO';
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.NESCOPrepaid.index)) {
      transactionType = 'NESPR';
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.NESCOPostpaid.index)) {
      transactionType = 'NESCO';
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.REBPrepaid.index)) {
      transactionType = 'REBPR';
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.B2BREFUND.index)) {
      transactionType = 'PAY';
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.Insurance.index)) {
      transactionType = selectedCompany.code;
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.MerchantPayment.index)) {
      transactionType = "MPAY";
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.WASADE.index)) {
      transactionType = "WASADE";
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.WASAKE.index)) {
      transactionType = "WASAKE";
    }
    // Ek Pay
    else if ((int.parse(Get.parameters['trnsType']) == TrnsType.BAKHRE.index)) {
      transactionType = "BAKHRE";
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.WZPDCE.index)) {
      transactionType = "WZPDCE";
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.JALGE.index)) {
      transactionType = "JALGE";
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.PASGE.index)) {
      transactionType = "PASGE";
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.LNTXE.index)) {
      transactionType = "LNTXE";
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
    if (setLoading) _isLoading = false;
    update();
  }

  /// Setting static Adamjee College
  List<CompanyModel> getDemoInstitution() {
    Map<String, dynamic> result = jsonDecode("""{
        "id": 143,
        "code": "ACC",
        "name": "Adamjee Cantonment College",
        "logo": "https://api.bdkepler.com/images/biller-icon/ACC.png",
        "flow": 2
      }""");

    companies = [InstitutionModel.fromJson(result)];
    foundCompanies = companies;
    return foundCompanies;
  }

  Future fetchCompanies(int trnsType) async {
    if (trnsType == TrnsType.Institution.index) {
      return fetchInstitutions();
    } else if (trnsType == TrnsType.Insurance.index) {
      return fetchInsuranceCompanies();
    } else if (trnsType == TrnsType.Utilities.index) {
      return fetchUtilities();
    }
  }

  Future<List<UtilityModel>> fetchUtilities() async {
    if (!isLoading) {
      isLoading = true;
      update();
    }
    Response response = await trnsRepo.getUtilities();
    if (response.statusCode == 200) {
      utilities = List<UtilityModel>.from(
          response.body.map((e) => UtilityModel.fromJson(e)).toList());
    }
    isLoading = false;
    update();
    return utilities;
  }

  Future<List<InstitutionModel>> fetchInstitutions() async {
    if (!isLoading) {
      isLoading = true;
      update();
    }
    Response response = await trnsRepo.getInstitutionList();
    if (response.statusCode == 200) {
      companies = response.body != null
          ? List<InstitutionModel>.from(
              response.body.map((e) => InstitutionModel.fromJson(e)).toList())
          : [];
      foundCompanies = companies;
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
    isLoading = false;
    update();
    return foundCompanies;
  }

  /// Get Institution Preview Payment Information
  Future<void> fetchInstitutionPreviewPayment() async {
    if (!isLoading) {
      isLoading = true;
      update();
    }

    trnsRepo
        .getInstitutionPreviewPayment(
            code: selectedCompany.code,
            billNumber: customerNumberController.text,
            notificationNumber: recipientPhoneNumberController.text)
        .then((Response response) {
      if (response.statusCode == 200) {
        institutePreviewPaymentModel =
            new InstitutePreviewPaymentModel.fromJson(response.body);

        // institutePaymentSummaryModel =
        //     new InstitutePaymentSummaryModel(
        //       transactionId: institutePreviewPaymentModel.response.transactionId,
        //       billAmount: institutePreviewPaymentModel.billAmount,
        //       accountNumber: institutePreviewPaymentModel.payload("accountNumber") ?
        //     );

        if (institutePreviewPaymentModel.response.responseType.toLowerCase() ==
            ResponseType.success.get()) {
          Get.toNamed(RouteHelper.getTrnsInfoConfirmationScreen(
              int.parse(Get.parameters['trnsType'])));
        } else if (institutePreviewPaymentModel.response.responseType
                .toLowerCase() ==
            ResponseType.info.get()) {
          showMessageDialog(
              isDismissible: true,
              isError: false,
              bodyContent: Column(
                children: [
                  Text(
                    'bill_already_paid'.tr,
                    style: TextStyle(
                        fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                        color: PrimaryColor),
                  )
                ],
              ),
              bodyIcon: ImageConstants.BILL_PAY_SUCCESS,
              footerBgColor: PrimaryColor,
              footerContent: Text(
                'home'.tr,
                style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
              ),
              onClose: () => Get.offAllNamed(RouteHelper.getDashboardRoute()),
              footerWidgetOnTap: () =>
                  Get.offAllNamed(RouteHelper.getDashboardRoute()));
        } else if (institutePreviewPaymentModel.response.responseType ==
            ResponseType.error.get()) {
          showModalErrorMessage(
              institutePreviewPaymentModel.response.responseMessage);
        }
      } else {
        showMessageDialog(
            isError: true,
            isDismissible: true,
            onClose: () {},
            bodyContent: Text(
                response.body.containsKey('message')
                    ? response.body['message']
                    : 'something_went_wrong'.tr,
                textAlign: TextAlign.center),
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
    }).catchError((error) {
      showModalErrorMessage('something_went_wrong'.tr);
      print(error);
    });

    isLoading = false;
    update();
  }

  /// Function to Initialize Institute Payment
  ///
  /// Here we are fetching Institute Payment Charge & Current Balance.
  ///
  /// Then checking if we can make the payment or not.
  Future<Response> initializeInstitutePayment({String code}) async {
    if (!isLoading) {
      isLoading = true;
      update();
    }

    var actions = [getInstituteFeeCharge(code: code), fetchCurrentBalance()];

    List<Response> responses = await Future.wait(actions);

    if (responses.any((element) => element.statusCode != 200)) {
      showSnackBar(
          message: getMessagesFromListResponse(responses),
          type: SnackbarType.Failed.index);
    } else {
      setBalanceFromResponse(responses[1]);

      institutePreviewPaymentModel.chargeAmount =
          responses[0].body["chargeAmount"];

      institutePreviewPaymentModel.totalAmount =
          double.parse(institutePreviewPaymentModel.billAmount) +
              double.parse(institutePreviewPaymentModel.chargeAmount);

      if (institutePreviewPaymentModel.totalAmount > walletBalance) {
        showSnackBar(
            message: 'Insufficient Funds', type: SnackbarType.Failed.index);
      } else {
        Get.toNamed(RouteHelper.getTrnsSubmitScreen(
            int.parse(Get.parameters['trnsType'])));
      }
    }

    isLoading = false;
    update();
  }

  /// Get Institute Fee Charge.
  Future<Response> getInstituteFeeCharge({String code}) async {
    return trnsRepo.getInstitutionFeeCharge(
        toUserNumber: recipientPhoneNumberController.text,
        transactionType: code,
        amount: double.parse(institutePreviewPaymentModel.billAmount));
  }

  /// Function to submit Dynamic Institute Payment
  void dynamicInstitutionFeeSubmit(TrnsSubmitScreen that) async {
    // _isLoading = true;
    that.getProcessingDialog();
    update();

    await trnsRepo
        .dynamicInstitutionPaymentSubmit(
            amount: institutePreviewPaymentModel.billAmount,
            transactionId: institutePreviewPaymentModel.response.transactionId,
            pin: base64.encode(utf8.encode(that.pinCodeController.text)))
        .then((Response response) async {
      if (response.statusCode == 200) {
        var payload = {
          'trxId': response.body['transactionId'] != null
              ? response.body['transactionId']
              : getTrxID(response.body['message'].toString()),
          'charge': institutePreviewPaymentModel.chargeAmount,
          'message': response.body['message']
        };

        await fetchBalance();
        Get.back();
        that.getSuccessDialog(this, payload);
      } else if (response.statusCode == 400) {
        Get.back();
        that.getErrorDialog(this, response.body['message']);
      } else {
        Get.back();
        that.getErrorDialog(this, 'something_went_wrong'.tr);
      }
    }).catchError((onError) {
      Get.back();
      that.getErrorDialog(this, 'something_went_wrong'.tr);
    });

    _isLoading = false;
    update();
  }

  /// get Response Message from list of responses
  /// If we find any message from a list then return
  /// the first message
  String getMessagesFromListResponse(List<Response> responses,
      {String key = 'message'}) {
    responses.forEach((response) {
      if (response.body[key] != null || response.body[key] != "")
        return response.body[key];
      else if (response.body[key] != null || response.body[key] != "")
        return response.body[key];
      else
        return 'something_went_wrong'.tr;
    });

    return 'something_went_wrong'.tr;
  }

  /// get Response Message from response
  String getMessagesFromResponse(Response response, {String key = 'message'}) {
    return (response.body[key] != null && response.body[key] != "")
        ? response.body[key]
        : 'something_went_wrong'.tr;
  }

  Future<List<CompanyModel>> fetchInsuranceCompanies() async {
    if (!isLoading) {
      isLoading = true;
      update();
    }
    Response response = await trnsRepo.getInsuranceCompanies();
    if (response.statusCode == 200) {
      companies = response.body != null
          ? List<CompanyModel>.from(
              response.body.map((e) => CompanyModel.fromJson(e)).toList())
          : [];

      // Manually adding Wada Insurance
      // companies.add(CompanyModel(
      //     code: "WI",
      //     description: "Waadaa Insure",
      //     iconSource: AppConstants.WADA_INSURANCE["ICON"]));
      foundCompanies = companies;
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
    isLoading = false;
    update();
    return foundCompanies;
  }

  /// fetch merchant details
  Future<bool> fetchMerchant({@required String link}) async {
    if (!isLoading) {
      isLoading = true;
      update();
    }
    final response = await http.get(Uri.parse(link));
    MerchantModel merchant = new MerchantModel();
    bool isFetched = false;

    if (response.statusCode == 200) {
      merchant = MerchantModel.fromJson(jsonDecode(response.body));
      String _phoneNumber = merchant.accountNumber.toString();
      if (_phoneNumber.startsWith('8')) {
        _phoneNumber = _phoneNumber.substring(2);
      }
      recipientPhoneNumberController.text = _phoneNumber;
      merchantNameController.text = merchant.accountName;
      isFetched = true;
    } else {
      isFetched = false;
      showMessageDialog(
          isError: true,
          isDismissible: true,
          onClose: () {},
          bodyContent: Text("Please try again.", textAlign: TextAlign.center),
          footerContent: Text(
            'back'.tr,
            style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
          ),
          footerBgColor: ErrorColor,
          footerWidgetOnTap: () {
            Get.back();
          });
    }
    isLoading = false;
    update();
    return isFetched;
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

  Future<Response> getFeesAndCommission(String code, String ToUserNumber) {
    return trnsRepo.getFeesAndCommission(
        ToUserNumber: ToUserNumber.isEmpty
            ? recipientPhoneNumberController.text
            : ToUserNumber,
        TransactionType: code,
        Amount: amountTextController.text == ''
            ? null
            : double.parse(amountTextController.text));
  }

  /// For all of the Services sufficientBalanceCheck function used to check sufficient balance, fees & charges.
  /// But for BPDB Prepaid, DPDC Postpaid for some backend reason we have to get fees & commission separately.
  /// So, here we are we are getting fees & commission and current balance and then
  /// checking if total fees is smaller than current balance or not.
  void getFeesAndCommision(String code, String ToUserNumber) async {
    isNextLoading = true;
    update();

    var actions = [
      getFeesAndCommission(code, ToUserNumber),
      fetchCurrentBalance()
    ];

    List<Response> responses = await Future.wait(actions);

    if (responses.any((element) => element.statusCode != 200)) {
      // String message = "";

      // if (responses[0]?.body['message'] != null ||
      //     responses[0]?.body['message'] != "")
      //   message = responses[0]?.body['message'];
      // else if (responses[1]?.body['message'] != null ||
      //     responses[0]?.body['message'] != "")
      //   message = responses[1]?.body['message'];
      // else
      //   message = 'Something went wrong. Try later.';

      showSnackBar(
          message: 'Something went wrong. Try later.',
          type: SnackbarType.Failed.index);
    } else {
      setBalanceFromResponse(responses[1]);

      feesAndCommissionModel =
          new FeesAndCommissionModel.fromJson(jsonDecode(responses[0].body));

      if (feesAndCommissionModel.totalAmount > walletBalance) {
        showSnackBar(
            message: 'Insufficient Funds', type: SnackbarType.Failed.index);
      } else {
        Get.toNamed(RouteHelper.getTrnsSubmitScreen(
            int.parse(Get.parameters['trnsType'])));
      }
    }

    isNextLoading = false;
    update();
  }

  Future<void> getFeesAndCommissionForBPDB(
      String code, String ToUserNumber) async {
    isNextLoading = true;
    update();

    await getFeesAndCommission(code, ToUserNumber).then((response) async {
      if (response.statusCode != 200) {
        showSnackBar(
            message: response?.body['message']
                ? response?.body['message']
                : 'something_went_wrong'.tr,
            type: SnackbarType.Failed.index);
      } else {
        feesAndCommissionModel =
            new FeesAndCommissionModel.fromJson(jsonDecode(response.body));

        if (feesAndCommissionModel.totalAmount > walletBalance) {
          showSnackBar(
              message: 'Insufficient Funds', type: SnackbarType.Failed.index);
        } else {
          await trnsRepo
              .fetchBPDBBill(
                  meterNumber: customerNumberController.text,
                  billAmount: amountTextController.text,
                  notificationNumber: recipientPhoneNumberController.text)
              .then((response) {
            if (response.statusCode != 200) {
              String message = response.body.containsKey('message')
                  ? response.body['message']
                  : 'something_went_wrong'.tr;
              showModalErrorMessage(message);
            } else if (response.statusCode == 200) {
              bpdbprFetchModel = new BPDBPRFetchModel.fromJson(response.body);

              if (bpdbprFetchModel.responseType == "success") {
                Get.toNamed(RouteHelper.getTrnsInfoConfirmationScreen(
                    int.parse(Get.parameters['trnsType'])));
              } else if (bpdbprFetchModel.responseType == "info") {
                showMessageDialog(
                    isDismissible: true,
                    isError: false,
                    bodyContent: Column(
                      children: [
                        Text(
                          'bill_already_paid'.tr,
                          style: TextStyle(
                              fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                              color: PrimaryColor),
                        )
                      ],
                    ),
                    bodyIcon: ImageConstants.BILL_PAY_SUCCESS,
                    footerBgColor: PrimaryColor,
                    footerContent: Text(
                      'home'.tr,
                      style: TextStyle(
                          fontSize: Dimensions.FONT_SIZE_LARGE,
                          color: BtnTextColor),
                    ),
                    onClose: () =>
                        Get.offAllNamed(RouteHelper.getDashboardRoute()),
                    footerWidgetOnTap: () =>
                        Get.offAllNamed(RouteHelper.getDashboardRoute()));
              } else if (bpdbprFetchModel.responseType == "error") {
                showModalErrorMessage(bpdbprFetchModel.responseMessage);
              }
            }
          }).catchError((error) {
            showModalErrorMessage('something_went_wrong'.tr);
            print(error);
          });
        }
      }
    }).catchError((error) {
      showSnackBar(
          message: 'Something went wrong. Try later.',
          type: SnackbarType.Failed.index);
      print(error);
    });

    isNextLoading = false;
    update();
  }

  Future<Response> checkUserType(String number) {
    return trnsRepo.userType(number);
  }

  Future<Response> fetchRefundNumbers() async {
    return trnsRepo.fetchDSONumber();
  }

  Future<ResponseModel> initializeAmountInputScreen() async {
    isLoading = true;
    amountTextController.text = '';
    var trnsType = int.parse(Get.parameters['trnsType']);
    var actions = [trnsRepo.balanceCheck()];
    // if (trnsType == TrnsType.B2BREFUND.index) {
    //   recipientPhoneNumberController.text = '';
    //   actions.add(trnsRepo.fetchDSONumber());
    // }
    Future.wait(actions).then((responses) {
      setBalanceFromResponse(responses[0]);
      // if (trnsType == TrnsType.B2BREFUND.index) {
      //   if (responses[1].body != null &&
      //       responses[1].body?.containsKey('dsrNumber')) {
      //     recipientPhoneNumberController.text = responses[1].body['dsrNumber'];
      //   } else {
      //     showMessageDialog(
      //         onClose: () => backToHome(),
      //         isError: true,
      //         bodyContent: Text(
      //           'dso_error_text'.tr,
      //           textAlign: TextAlign.center,
      //         ),
      //         footerContent: Text(
      //           'home'.tr,
      //           style: TextStyle(
      //               fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
      //         ),
      //         footerBgColor: ErrorColor,
      //         footerWidgetOnTap: () => backToHome());
      //   }
      // }
      isLoading = false;
      update();
    }).catchError((err) {
      showMessageDialog(
          onClose: () => backToHome(),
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
          footerWidgetOnTap: () => backToHome());
      isLoading = false;
      update();
    });
  }

  Future<Response> fetchCurrentBalance() {
    return trnsRepo.balanceCheck();
  }

  Future<Response> fetchBalance() async {
    walletBalance = 0.00;
    Response response = await trnsRepo.balanceCheck();
    if (response.statusCode != 200) {
      ErrorMessage = 'something_went_wrong'.tr;
    } else {
      ErrorMessage = '';
      walletBalance = double.parse(
          double.parse(response.body["currentBalance"]).toStringAsFixed(2));
      print(response.body);
    }
    isLoading = false;
    update();
    return null;
  }

  Future<Response> fetchDescoPrepaidBreakdown() async {
    return trnsRepo.descoPrepaidConfirmBreakdown(
        customerNumberController.text, amountTextController.text);
  }

  Future<Response> fetchNescoPrepaidBreakdown() async {
    return trnsRepo.nescoPrepaidConfirmBreakdown(
        customerNumberController.text, amountTextController.text);
  }

  void fetchDescoPrepaidConfirmationBreakdown() async {
    if (!_isLoading) {
      _isLoading = true;
      update();
    }
    trnsRepo
        .descoPrepaidConfirmBreakdown(
            customerNumberController.text, amountTextController.text)
        .then((response) {
      if (response.statusCode == 200) {
        billBreakdown = response.body['message'];
        billType = response.body['billType'];
        billTransactionId = response.body['transactionId'];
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
      _isLoading = false;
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
      _isLoading = false;
      update();
    });
  }

  void fetchNidServices() async {
    if (!_isLoading) {
      _isLoading = true;
      update();
    }
    Response response = await trnsRepo.getNidServicesList();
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
      // institutionFeeSubmit(that);
      dynamicInstitutionFeeSubmit(that);
    } else if (trnsType == TrnsType.Insurance.index) {
      insuranceFeeSubmit(that);
    } else if (trnsType == TrnsType.B2BREFUND.index) {
      b2bRefundSubmit(that);
    } else if (trnsType == TrnsType.DESCOPostPaid.index) {
      descoPostPaidSubmit(that);
    } else if (trnsType == TrnsType.DESCOPrePaid.index) {
      descoPrePaidSubmit(that);
    } else if (trnsType == TrnsType.NESCOPostpaid.index) {
      nescoPostpaidSubmit(that);
    } else if (trnsType == TrnsType.NESCOPrepaid.index) {
      nescoPrepaidSubmit(that);
    } else if (trnsType == TrnsType.DPDCPostPaid.index) {
      dpdcPostpaidSubmit(that);
    } else if (trnsType == TrnsType.DPDCPrePaid.index) {
      DPDCPrePaidSubmit(that);
    } else if (trnsType == TrnsType.REBPrepaid.index) {
      REBPrepaidSubmit(that);
    } else if (trnsType == TrnsType.MerchantPayment.index) {
      merchantPaymentSubmit(that);
    } else if (trnsType == TrnsType.WASADE.index ||
        trnsType == TrnsType.WASAKE.index ||
        trnsType == TrnsType.BAKHRE.index ||
        trnsType == TrnsType.WZPDCE.index ||
        trnsType == TrnsType.PASGE.index ||
        trnsType == TrnsType.JALGE.index ||
        trnsType == TrnsType.LNTXE.index) {
      EkPaySubmit(that);
    } else if (trnsType == TrnsType.BPDBPR.index) {
      BPDBPRSubmit(that);
    } else if (trnsType == TrnsType.REBPostpaid.index) {
      REBPostpaidSubmit(that);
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
        flow: selectedCompany.flow,
        pin: base64.encode(utf8.encode(that.pinCodeController.text)));

    if (response.statusCode == 200) {
      var trxId = getTrxID(response.body['message'].toString());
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
      that.getErrorDialog(this, 'something_went_wrong'.tr);
    }

    _isLoading = false;

    update();
  }

  void insuranceFeeSubmit(TrnsSubmitScreen that) async {
    // _isLoading = true;
    that.getProcessingDialog();
    update();
    // await checkBalanceAndFetchCharges();
    Response response = await trnsRepo.insurancePaymentSubmit(
        policyNo: policyNumberController.text,
        policyType: selectedPolicyType,
        amount: double.parse(amountTextController.text),
        code: selectedCompany.code,
        notificationNumber: recipientPhoneNumberController.text,
        pin: base64.encode(utf8.encode(that.pinCodeController.text)));

    if (response.statusCode == 200) {
      var trxId = getTrxID(response.body['message'].toString());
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
      that.getErrorDialog(this, 'something_went_wrong'.tr);
    }

    _isLoading = false;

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
        pin: base64.encode(utf8.encode(that.pinCodeController.text)),
        billAmount: amountTextController.text,
        transactionId: billTransactionId);

    if (response.statusCode == 200) {
      var trxId = getTrxID(response.body['message'].toString());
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
      that.getErrorDialog(this, 'something_went_wrong'.tr);
    }

    _isLoading = false;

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
        billType: billType,
        transactionId: billTransactionId,
        amount: amountTextController.text,
        pin: base64.encode(utf8.encode(that.pinCodeController.text)));

    if (response.statusCode == 200) {
      var trxId = getTrxID(response.body['message'].toString());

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
      that.getErrorDialog(this, 'something_went_wrong'.tr);
    }

    _isLoading = false;

    update();
  }

  void fetchNescoPrepaidConfirmationBreakdown() async {
    if (!_isLoading) {
      _isLoading = true;
      update();
    }
    trnsRepo
        .nescoPrepaidConfirmBreakdown(
            customerNumberController.text, amountTextController.text)
        .then((response) {
      if (response.statusCode == 200) {
        billBreakdown = response.body['message'];
        billTransactionId = response.body['transactionId'];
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
      _isLoading = false;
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
      _isLoading = false;
      update();
    });
  }

  void nescoPrepaidSubmit(TrnsSubmitScreen that) async {
    // _isLoading = true;
    that.getProcessingDialog();
    update();
    // await checkBalanceAndFetchCharges();
    Response response = await trnsRepo.nescoPrepaidSubmit(
        notificationNumber: recipientPhoneNumberController.text,
        billNumber: customerNumberController.text,
        transactionId: billTransactionId,
        amount: amountTextController.text,
        pin: base64.encode(utf8.encode(that.pinCodeController.text)));

    if (response.statusCode == 200) {
      var trxId = getTrxID(response.body['message'].toString());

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
      that.getErrorDialog(this, 'something_went_wrong'.tr);
    }

    _isLoading = false;

    update();
  }

  // Future<ResponseModel> nescoPostpaidBillCheck() async {
  //   isNextLoading = true;
  //   update();
  //   final DateTime now = DateTime.now();
  //   String month = now.year.toString();
  //   month += (now.month - 1).toString().length == 1
  //       ? '0' + (now.month - 1).toString()
  //       : now.month.toString();
  //   billingMonthController.text = month;
  //   Response response =
  //       await trnsRepo.NESCOPostPaidDueCheck(customerNumberController.text);
  //   ResponseModel responseModel;
  //   if (response.statusCode == 200) {
  //     if (double.parse(response.body["billAmount"]) > 0) {
  //       amountTextController.text = (response.body["billAmount"]);
  //       Get.toNamed(RouteHelper.getTrnsInfoConfirmationScreen(
  //           int.parse(Get.parameters['trnsType'])));
  //     } else {
  //       showMessageDialog(
  //           isError: false,
  //           bodyContent: Column(
  //             children: [
  //               Text(
  //                 'Bill Already Paid!',
  //                 style: TextStyle(
  //                     fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
  //                     color: PrimaryColor),
  //               ),
  //               Text(
  //                 'Customer Number: ${customerNumberController.text}',
  //                 style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
  //               ),
  //             ],
  //           ),
  //           footerContent: Text(
  //             'home'.tr,
  //             style: TextStyle(
  //                 fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
  //           ),
  //           bodyIcon: ImageConstants.BILL_PAY_SUCCESS,
  //           footerBgColor: PrimaryColor,
  //           onClose: () => Get.offAllNamed(RouteHelper.getDashboardRoute()),
  //           footerWidgetOnTap: () =>
  //               Get.offAllNamed(RouteHelper.getDashboardRoute()));
  //     }
  //   } else {
  //     showCustomSnackBar('something_went_wrong'.tr);
  //   }
  //   isNextLoading = false;
  //   update();
  //   return responseModel;
  // }

  void nescoPostpaidSubmit(TrnsSubmitScreen that) async {
    // _isLoading = true;
    that.getProcessingDialog();
    update();
    // await checkBalanceAndFetchCharges();
    Response response = await trnsRepo.nescoPostpaidSubmit(
        notificationNumber: recipientPhoneNumberController.text,
        billNumber: customerNumberController.text,
        billMonth: selectedBillMonth + 1,
        billYear: selectedBillYear,
        billAmount: int.parse(amountTextController.text),
        transactionId: billTransactionId,
        pin: base64.encode(utf8.encode(that.pinCodeController.text)));

    if (response.statusCode == 200) {
      var trxId = getTrxID(response.body['message'].toString());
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
      that.getErrorDialog(this, 'something_went_wrong'.tr);
    }

    _isLoading = false;

    update();
  }

  void dpdcPostpaidSubmit(TrnsSubmitScreen that) async {
    // _isLoading = true;
    that.getProcessingDialog();
    update();

    Response response = await trnsRepo.dpdcPostpaidSubmit(
        notificationNumber: recipientPhoneNumberController.text,
        accountNumber: customerNumberController.text,
        // locationCode: locationCodeController.text,
        trxId: DPDCPostPaidtrxId,
        billMonth: billingMonthController.text,
        pin: base64.encode(utf8.encode(that.pinCodeController.text)));

    if (response.statusCode == 200) {
      var trxId = getTrxID(response.body['message'].toString());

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
      that.getErrorDialog(this, 'something_went_wrong'.tr);
    }

    _isLoading = false;

    update();
  }

  Future<Response> DPDCPrePaidFetch() async {
    return trnsRepo.DPDCPrePaidFetch(
        customerNo: customerNumberController.text,
        amount: amountTextController.text);
  }

  void DPDCPrePaidSubmit(TrnsSubmitScreen that) async {
    // _isLoading = true;
    that.getProcessingDialog();
    update();

    Response response = await trnsRepo.DPDCPrePaidSubmit(
        customerNo: customerNumberController.text,
        billAmount: amountTextController.text,
        notificationNumber: recipientPhoneNumberController.text,
        transactionId: dpdcFetchModal.transactionId,
        pin: base64.encode(utf8.encode(that.pinCodeController.text)));

    if (response.statusCode == 200) {
      var trxId = getTrxID(response.body['message'].toString());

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
      that.getErrorDialog(this, 'something_went_wrong'.tr);
    }

    _isLoading = false;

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
      var trxId = getTrxID(response.body['message'].toString());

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
      that.getErrorDialog(this, 'something_went_wrong'.tr);
    }

    _isLoading = false;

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
      var trxId = getTrxID(response.body['message'].toString());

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
      that.getErrorDialog(this, 'something_went_wrong'.tr);
    }

    _isLoading = false;

    update();
  }

  /// Submit for Polli Bidyut PrePaid "REBPR"
  void REBPrepaidSubmit(TrnsSubmitScreen that) async {
    that.getProcessingDialog(message: "${'making_payment'.tr}");
    update();
    Response response = await trnsRepo.REBPrepaidSubmit(
        notificationNumber: recipientPhoneNumberController.text,
        meterNumber: customerNumberController.text,
        amount: amountTextController.text,
        pin: base64.encode(utf8.encode(that.pinCodeController.text)));

    if (response.statusCode == 200) {
      var trxId = getTrxID(response.body['message'].toString());

      var payload = {'trxId': trxId};
      Get.back();
      that.getSuccessDialog(this, payload);
      // showSuccessDialogWithoutInfo(desc, this);
    } else if (response.statusCode == 400) {
      Get.back();
      that.getErrorDialog(this, response.body['message']);
      // ErrorMessage = 'something_went_wrong'.tr;
    } else {
      Get.back();
      that.getErrorDialog(this, 'something_went_wrong'.tr);
    }

    _isLoading = false;

    update();
  }

  Future<void> BPDBPRSubmit(TrnsSubmitScreen that) async {
    // _isLoading = true;
    that.getProcessingDialog();
    update();

    Response response = await trnsRepo.BPDBPRSubmit(
        meterNumber: customerNumberController.text,
        billAmount: amountTextController.text,
        notificationNumber: recipientPhoneNumberController.text,
        transactionId: bpdbprFetchModel.transactionId,
        pin: base64.encode(utf8.encode(that.pinCodeController.text)));

    if (response.statusCode == 200) {
      var trxId = getTrxID(response.body['message'].toString());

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
      that.getErrorDialog(this, 'something_went_wrong'.tr);
    }

    _isLoading = false;

    update();
  }

  void MockSubmit(TrnsSubmitScreen that) async {
    that.getProcessingDialog(message: "${'making_payment'.tr}");
    update();
    var trxId = "123456789";

    var payload = {'trxId': trxId};
    Get.back();
    that.getMockSuccessDialog(this, payload);

    _isLoading = false;

    update();
  }

  // fetch Polli Bidyut PrePaid Pending List
  Future<List<REBPrepaidServiceModel>> getREBPrepaidPendingList() async {
    if (!isLoading) {
      isLoading = true;
      update();
    }
    Response response = await trnsRepo.getREBPrepaidPendingList();
    var res = response.body['rebPendingTransactionList'];
    print("Res: $res");
    print("response.body: ${response.body}");
    if (response.statusCode == 200) {
      rebPrepaidServiceList = response.body != null
          ? List<REBPrepaidServiceModel>.from(response
              .body['rebPendingTransactionList']
              .map((e) => REBPrepaidServiceModel.fromJson(e))
              .toList())
          : [];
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
          });
    }
    _isLoading = false;
    update();
    return rebPrepaidServiceList;
  }

  /// Submit for Polli Bidyut PrePaid "REBPR"
  void REBPrepaidRetry(REBPrepaidScreen that, String transactionId) async {
    that.getProcessingDialog(message: "${'making_payment'.tr}");
    update();
    Response response =
        await trnsRepo.REBPrepaidRetry(transactionId: transactionId);

    if (response.statusCode == 200) {
      var payload = response.body['message'].toString().replaceAll(';', '\n');
      Get.back();
      that.getSuccessDialog(this, payload);
    } else if (response.statusCode == 400) {
      Get.back();
      that.getErrorDialog(this, response.body['message']);
      ErrorMessage = 'something_went_wrong'.tr;
    } else {
      Get.back();
      that.getErrorDialog(this, 'something_went_wrong'.tr);
    }

    _isLoading = false;

    update();
  }

  void sufficientBalanceCheck(String code) {
    isNextLoading = true;
    update();
    fetchFeesAndCharges(code).then((response) {
      isNextLoading = false;
      update();
      if (response.statusCode == 200) {
        FeesAndChargesModel feesAndCharges =
            new FeesAndChargesModel.fromJson(response.body);
        if (feesAndCharges.HasSufficientBalance) {
          Get.toNamed(RouteHelper.getTrnsSubmitScreen(
              int.parse(Get.parameters['trnsType'])));
        } else {
          showSnackBar(
              message: 'Insufficient Funds', type: SnackbarType.Failed.index);
        }
      } else {
        showSnackBar(
            message: 'Something went wrong. Try later.',
            type: SnackbarType.Failed.index);
      }
    }).catchError((error) {
      isNextLoading = false;
      update();
      showSnackBar(
          message: 'Something went wrong. Try later.',
          type: SnackbarType.Failed.index);
      print(error);
    });
  }

  /// Get Polli Bidyut Prepaid Receipt
  void REBPrepaidReceipt({TrnsSubmitScreen that, String trxId}) async {
    that.getProcessingDialog();
    update();
    Response response = await trnsRepo.REBPrepaidReceipt(trxId: trxId);
    if (response.statusCode == 200) {
      Get.back();
      ErrorMessage = '';
      _rebPrepaidReceiptModel = REBPrepaidReceiptModel.fromJson(response.body);
      // generateREBPrepaidPdf(_rebPrepaidReceiptModel);

      /// Using Generate PDF Function from Statement Controller
      Get.find<StatementController>()
          .generateREBPrepaidPdf(_rebPrepaidReceiptModel);

      // Get.toNamed(RouteHelper.getREBPrepaidReceipt(
      //     int.parse(Get.parameters['trnsType'])));
    } else {
      Get.back();
      var errorMessage = jsonDecode(response.body['message']);
      that.getErrorDialog(this, '${errorMessage['message']}');
    }
    _isLoading = false;
    update();
  }

  /// Get DPDC Postpaid Receipt
  void DPDCPostpaidReceipt({TrnsSubmitScreen that, String trxId}) async {
    that.getProcessingDialog();
    update();

    Response response = await trnsRepo.DPDCPostPaidReceipt(trxId: trxId);
    if (response.statusCode == 200) {
      Get.back();
      ErrorMessage = '';
      DPDCPostPaidReceiptModel dpdcPostPaidReceiptModel =
          DPDCPostPaidReceiptModel.fromJson(response.body);

      /// Using Generate PDF Function from Statement Controller
      Get.find<StatementController>()
          .generateDPDCPostpaidPdf(dpdcPostPaidReceiptModel);
    } else {
      Get.back();
      var errorMessage = jsonDecode(response.body['message']);
      that.getErrorDialog(this, '${errorMessage['message']}');
    }

    _isLoading = false;
    update();
  }

  /// Get BPDBPR Receipt
  void BPDBPRReceipt({TrnsSubmitScreen that, String trxId}) async {
    that.getProcessingDialog();
    update();

    Response response = await trnsRepo.BPDBPRReceipt(trxId: trxId);
    if (response.statusCode == 200) {
      Get.back();
      ErrorMessage = '';
      BPDBPRReceiptModel bpdbprReceiptModel =
          BPDBPRReceiptModel.fromJson(response.body);

      /// Using Generate PDF Function from Statement Controller
      Get.find<StatementController>().generateBPDBPRPdf(bpdbprReceiptModel);
    } else {
      Get.back();
      var errorMessage = jsonDecode(response.body['message']);
      that.getErrorDialog(this, '${errorMessage['message']}');
    }
    _isLoading = false;
    update();
    // BPDBPRReceiptModel bpdbprReceiptModel = BPDBPRReceiptModel(
    //     organizationName: "BPDB Prepaid",
    //     rechargeAmount: "1000",
    //     customerName: "Afif Rahman",
    //     vendingAmount: "1000.0",
    //     energyCost: "781.41",
    //     totalCharge: "218.59",
    //     demandCharge: "140",
    //     meterRent: "40",
    //     vat: "47.62",
    //     rebate: "-9.03",
    //     billAmount: "1000",
    //     serviceCharge: "10",
    //     totalPaidAmount: "1010.00",
    //     paymentDate: "Thu, Dec 30, 19:45:31",
    //     tapAccountNumber: "01780000000",
    //     transactionId: "GHVSHJSB78212",
    //     token: "9898-9898-9898-9898-9898",
    //     sequenceNumber: "22");

    /// Using Generate PDF Function from Statement Controller
    // Get.find<StatementController>().generateBPDBPRPdf(bpdbprReceiptModel);
  }

  /// Generate Polli Bidyut Prepaid Receipt PDF
  // generateREBPrepaidPdf(REBPrepaidReceiptModel model) async {
  //   pw.Widget pdfcontent = REBPrepaidReceiptPDF(model);
  //   generateReceiptPdf(pdfcontent);
  // }

  /// Get DPDC Prepaid Receipt
  void DPDCPrepaidReceipt({TrnsSubmitScreen that, String trxId}) async {
    that.getProcessingDialog();
    update();

    Response response = await trnsRepo.DPDCPrepaidReceipt(trxId: trxId);
    // print("Response Status Code: ${response.statusCode}");
    if (response.statusCode == 200) {
      Get.back();
      ErrorMessage = '';

      DPDCPrePaidReceiptModel dpdcPrePaidReceiptModel =
          DPDCPrePaidReceiptModel.fromJson(response.body);

      /// Using Generate PDF Function from Statement Controller
      Get.find<StatementController>()
          .generateDPDCPrepaidPdf(dpdcPrePaidReceiptModel);
    } else {
      Get.back();
      var errorMessage = jsonDecode(response.body['message']);
      that.getErrorDialog(this, '${errorMessage['message']}');
    }
    _isLoading = false;
    update();
  }

  void merchantPaymentSubmit(TrnsSubmitScreen that) async {
    // _isLoading = true;
    that.getProcessingDialog();
    update();
    // await checkBalanceAndFetchCharges();
    Response response = await trnsRepo.merchantPaymentSubmit(
        recipientNumber: recipientPhoneNumberController.text,
        amount: double.parse(amountTextController.text),
        notificationNumber:
            sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER),
        purpose: merchantPurposeInputController.text,
        pin: base64.encode(utf8.encode(that.pinCodeController.text)));
    Get.back();
    if (response.statusCode == 200) {
      var trxId = response.body['message'].toString().split('TxID:')[1].trim();
      // var chargeAmount = double.parse(response.body['message']
      //     .toString()
      //     .split('Received TK.')[1]
      //     .split('. Paid')[0]);

      var chargeAmount = 0;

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

  Future<Response> getNidCharges() async {
    return trnsRepo.nidCharges(
        nidNo: nidNumberTextController.text,
        correctionType: selectedCorrectionType.id);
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
      ErrorMessage = '';
      var trxId = response.body['message'].toString().split('TxID:')[1].trim();
      var payload = {'trxId': trxId, 'message': response.body['message']};
      // await checkBalanceAndFetchCharges();
      that.getSuccessDialog(this, payload);
    } else if (response.statusCode == 400) {
      Get.back();
      that.getErrorDialog(this, response.body['message']);
      // ErrorMessage = 'something_went_wrong'.tr;
    } else {
      Get.back();
      that.getErrorDialog(this, 'something_went_wrong'.tr);
    }
    _isLoading = false;

    update();
  }

  void gotoNextScreen() {
    if (formKey.currentState != null && formKey.currentState.validate()) {
      amountTextController.text = '';
      if (Get.parameters['trnsType'] == TrnsType.CashIn.index.toString()) {
        isNextLoading = true;
        update();
        checkUserType(recipientPhoneNumberController.text).then((response) {
          isNextLoading = false;
          update();
          if (response.statusCode == 200 &&
              response.body.containsKey('userType')) {
            if (response.body['userType'] == 'User')
              Get.toNamed(RouteHelper.getTrnsAmountInputScreen(
                  int.parse(Get.parameters['trnsType'])));
            else {
              showMessageDialog(
                  isError: true,
                  isDismissible: true,
                  onClose: () {},
                  bodyContent:
                      Text('user_not_found'.tr, textAlign: TextAlign.center),
                  footerContent: Text(
                    'back'.tr,
                    style: TextStyle(
                        fontSize: Dimensions.FONT_SIZE_LARGE,
                        color: BtnTextColor),
                  ),
                  footerBgColor: ErrorColor,
                  footerWidgetOnTap: () {
                    Get.back();
                  });
            }
          } else {
            showMessageDialog(
                isError: true,
                isDismissible: true,
                onClose: () {},
                bodyContent: Text('something_went_wrong'.tr,
                    textAlign: TextAlign.center),
                footerContent: Text(
                  'back'.tr,
                  style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_LARGE,
                      color: BtnTextColor),
                ),
                footerBgColor: ErrorColor,
                footerWidgetOnTap: () {
                  Get.back();
                });
          }
        }).catchError((error) {
          isNextLoading = false;
          update();
          showMessageDialog(
              isError: true,
              isDismissible: true,
              onClose: () {},
              bodyContent:
                  Text('something_went_wrong'.tr, textAlign: TextAlign.center),
              footerContent: Text(
                'back'.tr,
                style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
              ),
              footerBgColor: ErrorColor,
              footerWidgetOnTap: () {
                Get.back();
              });
        });
        // checkUserStatus();
        // Get.toNamed(RouteHelper.getTrnsAmountInputScreen(
        //     int.parse(Get.parameters['trnsType'])));
      } else if (Get.parameters['trnsType'] ==
          TrnsType.Institution.index.toString()) {
        if (Get.find<TrnsController>().selectedCompany.flow == 1) {
          Get.toNamed(RouteHelper.getTrnsInfoConfirmationScreen(
              int.parse(Get.parameters['trnsType'])));
        } else if (Get.find<TrnsController>().selectedCompany.flow == 2) {
          // InstitutionBillCheck();
          fetchInstitutionPreviewPayment();
        }
        // Get.toNamed(RouteHelper.getTrnsSubmitScreen(
        //     int.parse(Get.parameters['trnsType'])));
      } else if (Get.parameters['trnsType'] ==
          TrnsType.Insurance.index.toString()) {
        if (selectedBillUserType == BillUserType.Self.index) {
          recipientPhoneNumberController.text = trnsRepo.getUserMobile();
        }
        Get.toNamed(RouteHelper.getTrnsAmountInputScreen(
            int.parse(Get.parameters['trnsType'])));
      } else if (Get.parameters['trnsType'] ==
          TrnsType.DPDCPostPaid.index.toString()) {
        if (selectedBillUserType == BillUserType.Self.index) {
          recipientPhoneNumberController.text = trnsRepo.getUserMobile();
        }
        DPDCBillCheck();
      } else if (Get.parameters['trnsType'] ==
          TrnsType.DPDCPrePaid.index.toString()) {
        if (selectedBillUserType == BillUserType.Self.index) {
          recipientPhoneNumberController.text = trnsRepo.getUserMobile();
        }
        Get.toNamed(RouteHelper.getTrnsAmountInputScreen(
            int.parse(Get.parameters['trnsType'])));
      } else if (Get.parameters['trnsType'] ==
          TrnsType.DESCOPrePaid.index.toString()) {
        if (selectedBillUserType == BillUserType.Self.index) {
          recipientPhoneNumberController.text = trnsRepo.getUserMobile();
        }
        Get.toNamed(RouteHelper.getTrnsAmountInputScreen(
            int.parse(Get.parameters['trnsType'])));
      } else if (Get.parameters['trnsType'] ==
          TrnsType.DESCOPostPaid.index.toString()) {
        if (selectedBillUserType == BillUserType.Self.index) {
          recipientPhoneNumberController.text = trnsRepo.getUserMobile();
        }
        DESCOPostPaidBillCheck();
      } else if (Get.parameters['trnsType'] ==
          TrnsType.NESCOPostpaid.index.toString()) {
        if (selectedBillUserType == BillUserType.Self.index) {
          recipientPhoneNumberController.text = trnsRepo.getUserMobile();
        }
        NESCOPostPaidBillCheck();
      } else if (Get.parameters['trnsType'] ==
          TrnsType.NESCOPrepaid.index.toString()) {
        if (selectedBillUserType == BillUserType.Self.index) {
          recipientPhoneNumberController.text = trnsRepo.getUserMobile();
        }
        Get.toNamed(RouteHelper.getTrnsAmountInputScreen(
            int.parse(Get.parameters['trnsType'])));
      }
      // else if (Get.parameters['trnsType'] ==
      //     TrnsType.NESCOPostpaid.index.toString()) {
      //   if (selectedBillUserType == BillUserType.Self.index) {
      //     recipientPhoneNumberController.text = trnsRepo.getUserMobile();
      //   }
      //   nescoPostpaidBillCheck();
      // }
      else if (Get.parameters['trnsType'] ==
          TrnsType.REBPrepaid.index.toString()) {
        if (selectedBillUserType == BillUserType.Self.index) {
          recipientPhoneNumberController.text = trnsRepo.getUserMobile();
        }
        Get.toNamed(RouteHelper.getTrnsAmountInputScreen(
            int.parse(Get.parameters['trnsType'])));
        // Get.toNamed(RouteHelper.getREBPrepaidRoute(
        //     int.parse(Get.parameters['trnsType'])));
      }
      // REB Postpaid Bill Fetch
      else if (Get.parameters['trnsType'] ==
          TrnsType.REBPostpaid.index.toString()) {
        if (selectedBillUserType == BillUserType.Self.index) {
          recipientPhoneNumberController.text = trnsRepo.getUserMobile();
        }

        fetchREBPostpaidBill(billerId: customerNumberController.text);

        // to try demo data
        // fetchREBPostpaidBill(billerId: customerNumberController.text).then(
        //     (value) => Get.toNamed(RouteHelper.getTrnsInfoConfirmationScreen(
        //         int.parse(Get.parameters['trnsType']))));
      } else if (Get.parameters['trnsType'] ==
          TrnsType.MerchantPayment.index.toString()) {
        isNextLoading = true;
        update();
        checkUserType(recipientPhoneNumberController.text).then((response) {
          isNextLoading = false;
          merchantNameController.text = "";
          update();
          if (response.statusCode == 200 &&
              response.body.containsKey('userType')) {
            if (response.body['userType'] == 'Merchant') {
              merchantNameController.text == ""
                  ? merchantNameController.text = response.body['userName']
                  : "";
              Get.toNamed(RouteHelper.getTrnsAmountInputScreen(
                  int.parse(Get.parameters['trnsType'])));
            } else {
              showMessageDialog(
                  isError: true,
                  isDismissible: true,
                  onClose: () {},
                  bodyContent: Text('merchant_not_found'.tr,
                      textAlign: TextAlign.center),
                  footerContent: Text(
                    'back'.tr,
                    style: TextStyle(
                        fontSize: Dimensions.FONT_SIZE_LARGE,
                        color: BtnTextColor),
                  ),
                  footerBgColor: ErrorColor,
                  footerWidgetOnTap: () {
                    Get.back();
                  });
            }
          } else {
            showMessageDialog(
                isError: true,
                isDismissible: true,
                onClose: () {},
                bodyContent: Text('something_went_wrong'.tr,
                    textAlign: TextAlign.center),
                footerContent: Text(
                  'back'.tr,
                  style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_LARGE,
                      color: BtnTextColor),
                ),
                footerBgColor: ErrorColor,
                footerWidgetOnTap: () {
                  Get.back();
                });
          }
        }).catchError((error) {
          isNextLoading = false;
          update();
          showMessageDialog(
              isError: true,
              isDismissible: true,
              onClose: () {},
              bodyContent:
                  Text('something_went_wrong'.tr, textAlign: TextAlign.center),
              footerContent: Text(
                'back'.tr,
                style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
              ),
              footerBgColor: ErrorColor,
              footerWidgetOnTap: () {
                Get.back();
              });
        });

        // Get.toNamed(RouteHelper.getTrnsAmountInputScreen(
        //     int.parse(Get.parameters['trnsType'])));
      }
      // Ek Pay
      else if (
          // Get.parameters['trnsType'] == TrnsType.BPDBPR.index.toString() ||
          Get.parameters['trnsType'] == TrnsType.WASADE.index.toString() ||
              Get.parameters['trnsType'] == TrnsType.WASAKE.index.toString() ||
              Get.parameters['trnsType'] == TrnsType.BAKHRE.index.toString() ||
              Get.parameters['trnsType'] == TrnsType.WZPDCE.index.toString() ||
              Get.parameters['trnsType'] == TrnsType.JALGE.index.toString() ||
              Get.parameters['trnsType'] == TrnsType.PASGE.index.toString() ||
              Get.parameters['trnsType'] == TrnsType.LNTXE.index.toString()) {
        if (selectedBillUserType == BillUserType.Self.index) {
          recipientPhoneNumberController.text = trnsRepo.getUserMobile();
        }
        EkPayDueCheck();
      } else if (Get.parameters['trnsType'] ==
          TrnsType.BPDBPR.index.toString()) {
        if (selectedBillUserType == BillUserType.Self.index) {
          recipientPhoneNumberController.text = trnsRepo.getUserMobile();
        }
        Get.toNamed(RouteHelper.getTrnsAmountInputScreen(
            int.parse(Get.parameters['trnsType'])));
      } else if (Get.parameters['trnsType'] ==
          TrnsType.NIDFees.index.toString()) {
        TrnsController controller = Get.find<TrnsController>();
        if (controller.formKey?.currentState?.fields['nidNumber'].isValid &&
            controller
                .formKey?.currentState?.fields['serviceTypeSelector'].isValid) {
          if (controller.selectedBillUserType == BillUserType.Self.index) {
            controller.recipientPhoneNumberController.text =
                controller.trnsRepo.getUserMobile();
          }
          fetchNidCharges();
        }
      }
    }
  }

  void fetchNidCharges() {
    TrnsController controller = Get.find<TrnsController>();
    controller.isNextLoading = true;
    controller.update();
    controller.getNidCharges().then((response) {
      if (response.body['Amount'] == null) {
        controller.isNextLoading = false;
        String message = '';
        if (response.body['message'] != null) {
          message = response.body['message'];
        } else {
          message = 'invalid_nid_number'.tr;
        }
        controller.update();
        showMessageDialog(
            onClose: () => Get.back(),
            isError: true,
            bodyContent: Text(message, textAlign: TextAlign.center),
            footerContent: Text(
              'try_again'.tr,
              style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
            ),
            footerBgColor: ErrorColor,
            footerWidgetOnTap: () => Get.back());
      } else {
        controller.isNextLoading = false;
        controller.update();
        Get.toNamed(RouteHelper.getTrnsInfoConfirmationScreen(
            int.parse(Get.parameters['trnsType'])));
      }
    });
  }

  /// Check Institution Bill
  Future<ResponseModel> InstitutionBillCheck() async {
    isNextLoading = true;
    update();
    billingMonthController.text = institutionBillMonth;
    Response response = await trnsRepo.InstitutionDueFetch(
        regNo: recipientPhoneNumberController.text,
        billDate: institutionBillMonth,
        institutionCode: selectedCompany.code);
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      var processedRes = jsonDecode(response.body["billAmount"]);
      if (processedRes != '' && processedRes > 0) {
        amountTextController.text = (response.body["billAmount"]);
        Get.toNamed(RouteHelper.getTrnsInfoConfirmationScreen(
            int.parse(Get.parameters['trnsType'])));
      } else if (response.body["billAmount"].contains("\"\"")) {
        showMessageDialog(
            onClose: () => Get.back(),
            isError: true,
            bodyContent: Text('invalid_institution_details'.tr,
                textAlign: TextAlign.center),
            footerContent: Text(
              'try_again'.tr,
              style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
            ),
            footerBgColor: ErrorColor,
            footerWidgetOnTap: () => Get.back());
      } else {
        showMessageDialog(
            isDismissible: true,
            isError: false,
            bodyContent: Column(
              children: [
                Text(
                  'Bill Already Paid!',
                  style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                      color: PrimaryColor),
                ),
                Text(
                  'Student ID: ${recipientPhoneNumberController.text}',
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
                ),
                Text(
                  'bill_month'.tr + ' : ${billMonths[institutionBillMonth]}',
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
              ],
            ),
            bodyIcon: ImageConstants.BILL_PAY_SUCCESS,
            footerBgColor: PrimaryColor,
            footerContent: Text(
              'home'.tr,
              style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
            ),
            onClose: () => Get.offAllNamed(RouteHelper.getDashboardRoute()),
            footerWidgetOnTap: () =>
                Get.offAllNamed(RouteHelper.getDashboardRoute()));
      }
    } else {
      String message = response.body.containsKey('message')
          ? response.body['message']
          : 'something_went_wrong'.tr;
      showModalErrorMessage(message);
    }
    isNextLoading = false;
    update();
    return responseModel;
  }

  Future<ResponseModel> DPDCBillCheck() async {
    isNextLoading = true;
    update();
    // final DateTime now = DateTime.now();
    // String month = now.year.toString();
    // month += (now.month - 1).toString().length == 1
    //     ? '0' + (now.month - 1).toString()
    //     : now.month.toString();
    // var newDate = new DateTime(now.year, now.month - 1, now.day);
    // String month = newDate.year.toString();
    // month += newDate.month.toString().length == 1
    //     ? '0' + newDate.month.toString()
    //     : newDate.month.toString();
    // billingMonthController.text = month;

    billingMonthController.text = DPDCPostPaidBillMonth;
    Response response = await trnsRepo.DPDCDueFetch(billingMonthController.text,
        customerNumberController.text, recipientPhoneNumberController.text);
    ResponseModel responseModel;

    if (response.statusCode == 200) {
      var billAmount = null;

      // check if bill amount is not null then assign
      if (response.body["billAmount"] != null) {
        billAmount = jsonDecode(response.body["billAmount"]);
      }

      /// if bill amount is null or it contains specific chars
      /// it means invalid dpdc details
      /// from backend they did not send proper response -_-
      /// so we need to handle the issue this way!
      if (billAmount == null || billAmount.toString().contains("\"\"")) {
        showMessageDialog(
            onClose: () => Get.back(),
            isError: true,
            bodyContent:
                Text('invalid_dpdc_details'.tr, textAlign: TextAlign.center),
            footerContent: Text(
              'try_again'.tr,
              style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
            ),
            footerBgColor: ErrorColor,
            footerWidgetOnTap: () => Get.back());
      }

      /// else if bill amount is not null and not empty and greater than 0
      /// it means we have a bill to pay.
      else if (billAmount != '' && billAmount != null && billAmount > 0) {
        customerNumber = (response.body["customerNo"]);
        customerName = (response.body["customerName"]);

        locationCodeController.text = (response.body["locationCode"]);
        amountTextController.text = (response.body["billAmount"]);
        DPDCPostPaidtrxId = response.body["transactionId"];
        lastDateOfPayment = response.body["lastPayDate"];
        Get.toNamed(RouteHelper.getTrnsInfoConfirmationScreen(
            int.parse(Get.parameters['trnsType'])));
      }

      /// else if bill amount is equal to or less than 0
      /// it means we have already paid the bill
      else if (billAmount <= 0) {
        showMessageDialog(
            isDismissible: true,
            isError: false,
            bodyContent: Column(
              children: [
                Text(
                  'Bill Already Paid!',
                  style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                      color: PrimaryColor),
                ),
                Text(
                  'Customer Number: ${customerNumberController.text}',
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
                ),
                // Text(
                //   'Location Code: ${locationCodeController.text}',
                //   style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
                // ),
                Text(
                  // 'Bill Month: ${AppConstants.Months[now.month - 1]} ${now.year}',
                  'bill_month'.tr + ': ${billMonths[DPDCPostPaidBillMonth]}',
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
                ),
              ],
            ),
            bodyIcon: ImageConstants.BILL_PAY_SUCCESS,
            footerBgColor: PrimaryColor,
            footerContent: Text(
              'home'.tr,
              style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
            ),
            onClose: () => Get.offAllNamed(RouteHelper.getDashboardRoute()),
            footerWidgetOnTap: () =>
                Get.offAllNamed(RouteHelper.getDashboardRoute()));
      }
    } else {
      String message = response.body.containsKey('message')
          ? response.body['message']
          : 'something_went_wrong'.tr;
      showModalErrorMessage(message);
    }
    isNextLoading = false;
    update();
    return responseModel;
  }

  Future<ResponseModel> DESCOPostPaidBillCheck() async {
    isNextLoading = true;
    update();
    // final DateTime now = DateTime.now();
    // String month = now.year.toString();
    // month += (now.month - 1).toString().length == 1
    //     ? '0' + (now.month - 1).toString()
    //     : now.month.toString();
    // billingMonthController.text = month;
    billingMonthController.text = DPDCPostPaidBillMonth;
    Response response =
        await trnsRepo.DESCOPostPaidDueCheck(customerNumberController.text);
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      if (double.parse(response.body["billAmount"]) > 0) {
        amountTextController.text = (response.body["billAmount"]);
        billTransactionId = response.body['transactionId'];

        Get.toNamed(RouteHelper.getTrnsInfoConfirmationScreen(
            int.parse(Get.parameters['trnsType'])));
      } else {
        showMessageDialog(
            isError: false,
            bodyContent: Column(
              children: [
                Text(
                  'Bill Already Paid!',
                  style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                      color: PrimaryColor),
                ),
                Text(
                  'Customer Number: ${customerNumberController.text}',
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
                ),
              ],
            ),
            footerContent: Text(
              'home'.tr,
              style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
            ),
            bodyIcon: ImageConstants.BILL_PAY_SUCCESS,
            footerBgColor: PrimaryColor,
            onClose: () => Get.offAllNamed(RouteHelper.getDashboardRoute()),
            footerWidgetOnTap: () =>
                Get.offAllNamed(RouteHelper.getDashboardRoute()));
      }
    } else {
      String message = response.body.containsKey('message')
          ? response.body['message']
          : 'something_went_wrong'.tr;
      showModalErrorMessage(message);
    }
    isNextLoading = false;
    update();
    return responseModel;
  }

  void showModalErrorMessage(message) {
    showMessageDialog(
        isError: true,
        bodyContent: Text(message, textAlign: TextAlign.center),
        footerContent: Text(
          'try_again'.tr,
          style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
        ),
        footerBgColor: ErrorColor,
        footerWidgetOnTap: () => Get.back());
  }

  Future<ResponseModel> NESCOPostPaidBillCheck() async {
    isNextLoading = true;
    update();
    final DateTime now = DateTime.now();
    String month = now.year.toString();
    month += (now.month - 1).toString().length == 1
        ? '0' + (now.month - 1).toString()
        : now.month.toString();
    billingMonthController.text = month;
    Response response = await trnsRepo.NESCOPostPaidDueCheck(
        customerNumberController.text, selectedBillMonth + 1, selectedBillYear);
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      if (double.parse(response.body["billAmount"]) > 0) {
        amountTextController.text = (response.body["billAmount"]);
        billTransactionId = response.body['transactionId'];
        customerName = response.body['customerName'];
        Get.toNamed(RouteHelper.getTrnsInfoConfirmationScreen(
            int.parse(Get.parameters['trnsType'])));
      } else {
        showMessageDialog(
            isError: false,
            bodyContent: Column(
              children: [
                Text(
                  'Bill Already Paid!',
                  style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                      color: PrimaryColor),
                ),
                Text(
                  'Customer Number: ${customerNumberController.text}',
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
                ),
              ],
            ),
            footerContent: Text(
              'home'.tr,
              style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
            ),
            bodyIcon: ImageConstants.BILL_PAY_SUCCESS,
            footerBgColor: PrimaryColor,
            onClose: () => Get.offAllNamed(RouteHelper.getDashboardRoute()),
            footerWidgetOnTap: () =>
                Get.offAllNamed(RouteHelper.getDashboardRoute()));
      }
    } else {
      String message = response.body.containsKey('message')
          ? response.body['message']
          : 'something_went_wrong'.tr;
      showModalErrorMessage(message);
    }
    isNextLoading = false;
    update();
    return responseModel;
  }

  void resetCompanyValues() {
    isLoading = false;
    ErrorMessage = '';
    recipientPhoneNumberController.text = '';
    recipientShortName.text = '';
    noOfMonths = 1;
  }

  void nextPageFromCompanies() {
    isLoading = false;
    Get.toNamed(RouteHelper.getTrnsInfoInputScreen(
        int.parse(Get.parameters['trnsType'])));
  }

  void onTryAgainTap(pinCodeController) {
    resetValues(pinCodeController: pinCodeController);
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
    return selectedCompany != null ? selectedCompany.description : '';
  }

  String getTrxID(String message) {
    if (message == null || message == "") {
      return "-";
    } else if (message.contains("TxID:")) {
      String modiffied = message.toString().split('TxID:').last.trim();
      if (modiffied.contains(".")) {
        print(modiffied.split(".").first.trim());
        return modiffied.split(".").first.trim();
      } else if (modiffied.contains(" ")) {
        return modiffied.split(" ").first.trim();
      }
      return modiffied;
    } else if (message.contains("TxId:")) {
      return message.toString().split('TxId:').last.trim();
    } else if (message.contains("TxID#")) {
      return message.toString().split('TxID#').last.trim();
    } else {
      return "-";
    }
  }

  /// This function is called whenever the text field changes
  onSearchTextChanged(String enteredKeyword) {
    List<CompanyModel> _searchResults = [];

    enteredKeyword.isEmpty
        ? _searchResults = companies
        : _searchResults = companies.where((company) {
            return company.description
                    .toLowerCase()
                    .contains(enteredKeyword.toLowerCase()) ||
                company.code
                    .toLowerCase()
                    .contains(enteredKeyword.toLowerCase());
          }).toList();

    foundCompanies = _searchResults;
    update();
  }

  /// ___________ Ek Pay ___________

  /// This function is called to get Wasa Bill Types
  List<DropdownMenuItem<String>> getEkPayBillTypes() {
    return trnsRepo.getEkPayBillTypes();
  }

  /// This function is called to check Ek Pay Due
  Future<ResponseModel> EkPayDueCheck() async {
    isNextLoading = true;
    update();
    print(selectedEkPayBillType);
    Response response = await trnsRepo.EkPayDueCheck(
        billNo: customerNumberController.text,
        billerType: selectedEkPayBillerType.toString(),
        billType: selectedEkPayBillType,
        billMobileNo: ekPayMobileNumberController.text);

    ResponseModel responseModel;
    if (response.statusCode == 200) {
      if (double.parse(response.body["billAmount"]) > 0) {
        amountTextController.text = (response.body["billAmount"]);
        ekPayTransactionId = (response.body['transactionId']);
        ekPayDueDate = (response.body['dueDate']);
        response.body['customerName'] != null
            ? customerName = response.body['customerName']
            : customerName = '';
        Get.toNamed(RouteHelper.getTrnsInfoConfirmationScreen(
            int.parse(Get.parameters['trnsType'])));
      } else {
        showMessageDialog(
            isError: false,
            bodyContent: Column(
              children: [
                Text(
                  "bill_already_paid".tr,
                  style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                      color: PrimaryColor),
                ),
                int.parse(Get.parameters['trnsType']) == TrnsType.BAKHRE.index
                    ? Text(
                        '${"customer_online_code".tr + ": " + customerNumberController.text}',
                        style:
                            TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
                      )
                    : int.parse(Get.parameters['trnsType']) ==
                            TrnsType.WZPDCE.index
                        ? Text(
                            '${"account_number".tr + ": " + customerNumberController.text}',
                            style: TextStyle(
                                fontSize: Dimensions.FONT_SIZE_DEFAULT),
                          )
                        : Text(
                            '${"bill_number".tr + ": " + customerNumberController.text}',
                            style: TextStyle(
                                fontSize: Dimensions.FONT_SIZE_DEFAULT),
                          ),
              ],
            ),
            footerContent: Text(
              'home'.tr,
              style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
            ),
            bodyIcon: ImageConstants.BILL_PAY_SUCCESS,
            footerBgColor: PrimaryColor,
            onClose: () => Get.offAllNamed(RouteHelper.getDashboardRoute()),
            footerWidgetOnTap: () =>
                Get.offAllNamed(RouteHelper.getDashboardRoute()));
      }
    } else {
      String message = response.body.containsKey('message')
          ? response.body['message']
          : 'something_went_wrong'.tr;
      showModalErrorMessage(message);
    }
    isNextLoading = false;
    update();
    return responseModel;
  }

  /// This function is called to submit Ek Pay
  Future<void> EkPaySubmit(TrnsSubmitScreen that) async {
    // _isLoading = true;
    that.getProcessingDialog();
    update();

    Response response = await trnsRepo.EkPaySubmit(
        billerType: selectedEkPayBillerType,
        billNo: customerNumberController.text,
        billType: selectedEkPayBillType,
        billMobileNo: ekPayMobileNumberController.text,
        billAmount: amountTextController.text,
        transactionId: ekPayTransactionId,
        fee: chargeAmount.toString(),
        notificationNumber: recipientPhoneNumberController.text,
        pin: base64.encode(utf8.encode(that.pinCodeController.text)));

    if (response.statusCode == 200) {
      var trxId = getTrxID(response.body['message'].toString());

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
      that.getErrorDialog(this, 'something_went_wrong'.tr);
    }

    _isLoading = false;

    update();
  }

  /// This function is called to get DPDC Post Paid Bill Months
  List<DropdownMenuItem<String>> getDPDCBillMonths() {
    return trnsRepo.getDPDCBillMonths();
  }

  /// This function is called to get Bill Months
  List<DropdownMenuItem<String>> getBillMonths() {
    return trnsRepo.getBillMonths();
  }

  // Fetch REB Postpaid Bill details
  Future<Response> fetchREBPostpaidBill({String billerId}) async {
    isNextLoading = true;
    update();

    Response response = await trnsRepo.fetchREBPostpaidBill(
        billerId: billerId,
        notificationNumber: "88" + recipientPhoneNumberController.text);

    if (response.statusCode != 200) {
      String message = response.body.containsKey('message')
          ? response.body['message']
          : 'something_went_wrong'.tr;
      showModalErrorMessage(message);
    } else if (response.statusCode == 200) {
      rebpostpaidfetchmodal = new REBPOSTPAIDFETCHMODAL.fromJson(response.body);

      if (rebpostpaidfetchmodal.responseType == "success") {
        Get.toNamed(RouteHelper.getTrnsInfoConfirmationScreen(
            int.parse(Get.parameters['trnsType'])));

        // print("REB Post paid bill: ${rebpostpaidfetchmodal.billAmount}");
        // print("REB Post paid payload: ${rebpostpaidfetchmodal.payload}");
        // print("REB Post paid date: ${rebpostpaidfetchmodal.date}");
      } else if (rebpostpaidfetchmodal.responseType == "info") {
        showMessageDialog(
            isDismissible: true,
            isError: false,
            bodyContent: Column(
              children: [
                Text(
                  'bill_already_paid'.tr,
                  style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                      color: PrimaryColor),
                )
              ],
            ),
            bodyIcon: ImageConstants.BILL_PAY_SUCCESS,
            footerBgColor: PrimaryColor,
            footerContent: Text(
              'home'.tr,
              style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
            ),
            onClose: () => Get.offAllNamed(RouteHelper.getDashboardRoute()),
            footerWidgetOnTap: () =>
                Get.offAllNamed(RouteHelper.getDashboardRoute()));
      } else if (rebpostpaidfetchmodal.responseType == "error") {
        showModalErrorMessage(rebpostpaidfetchmodal.responseMessage);
      }
      print("REB Post paid response: ${rebpostpaidfetchmodal.responseMessage}");
    }
    isNextLoading = false;
    update();

    return response;
  }

  // Submit REB Postpaid

  void REBPostpaidSubmit(TrnsSubmitScreen that) async {
    // _isLoading = true;
    that.getProcessingDialog();
    update();

    Response response = await trnsRepo.REBPostpaidSubmit(
        billerId: rebpostpaidfetchmodal.billerCode,
        transactionId: rebpostpaidfetchmodal.transactionId,
        notificationNumber: "88" + recipientPhoneNumberController.text,
        pin: base64.encode(utf8.encode(that.pinCodeController.text)));

    if (response.statusCode == 200) {
      print("REB Postpaid Submit: ${response.body}");

      if (response.body['responseType'] == 'error') {
        Get.back();
        that.getErrorDialog(this, response.body['responseMessage']);
      } else if (response.body['responseType'] == 'success') {
        var trxId = response.body['transactionId'].toString();

        var payload = {'trxId': trxId, 'charge': 0};
        Get.back();
        that.getSuccessDialog(this, payload);
      }
    } else if (response.statusCode == 400) {
      Get.back();
      that.getErrorDialog(
          this,
          response.body.containsKey('message')
              ? response.body['message']
              : 'something_went_wrong'.tr);
    } else {
      Get.back();
      that.getErrorDialog(this, 'something_went_wrong'.tr);
    }

    _isLoading = false;

    update();
  }

  /// Get REB Postpaid Receipt
  void REBPostpaidReceipt({TrnsSubmitScreen that, String trxId}) async {
    that.getProcessingDialog();
    update();

    Response response = await trnsRepo.REBPostpaidReceipt(trxId: trxId);
    if (response.statusCode == 200) {
      Get.back();
      ErrorMessage = '';
      _rebPostpaidReceiptModel =
          REBPostpaidReceiptModel.fromJson(response.body);

      /// Using Generate PDF Function from Statement Controller
      Get.find<StatementController>()
          .generateREBPostpaidPdf(_rebPostpaidReceiptModel);
    } else {
      Get.back();
      var errorMessage = jsonDecode(response.body['message']);
      that.getErrorDialog(this, '${errorMessage['message']}');
    }
    _isLoading = false;
    update();
  }
}

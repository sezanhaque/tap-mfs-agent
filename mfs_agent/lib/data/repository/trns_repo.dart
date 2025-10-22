import 'package:agentapp/controller/localization_controller.dart';
import 'package:agentapp/controller/trns_controller.dart';
import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/date_time_util.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../helper/app_utlis.dart';

class TrnsRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  String getUserToken() {
    return sharedPreferences.getString(AppConstants.TOKEN) ?? "";
  }

  TrnsRepo({required this.sharedPreferences, required this.apiClient});

  Future<Response> getNidServicesList() async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.getData(
      AppConstants.NID_SERVICES_LIST,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> descoPrepaidConfirmBreakdown(meterNo, amount) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.postData(
      AppConstants.DESCO_PREPAID_CONFIRMATION_BREAKDOWN +
          // '?meterNo=661120014510&amount=500',
          '?meterNo=${meterNo}&amount=${amount}',
      {},
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> nescoPrepaidConfirmBreakdown(meterNo, amount) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.postData(
      AppConstants.NESCO_PREPAID_CONFIRMATION_BREAKDOWN +
          // '?meterNo=661120014510&amount=500',
          '?customerNo=${meterNo}&amount=${amount}',
      {},
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> getPaymentCharge({
    transactionType,
    amount,
    toUserNumber,
  }) async {
    var body = {
      "fromUserNumber": sharedPreferences.getString(
        AppConstants.USER_MOBILE_NUMBER,
      ),
      "toUserNumber": toUserNumber,
      "transactionType": transactionType,
      "amount": 40,
    };
    print(body);
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.postData(
      AppConstants.BILL_CHARGE,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> nidCharges({
    String? nidNo,
    int? correctionType,
    int serviceType = 1,
  }) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.getData(
      '${AppConstants.NID_FEE_CHARGES}?nidNo=$nidNo&correctionType=$correctionType&serviceType=$serviceType',
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> nidFeePayment({
    String? nidNo,
    int? correctionType,
    String? notificationNumber,
    String? pin,
    int serviceType = 1,
  }) async {
    var body = {
      'nidNo': nidNo,
      'correctionType': correctionType,
      'notificationNumber': notificationNumber,
      'pin': pin,
      'serviceType': serviceType,
    };
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.postData(
      AppConstants.NID_FEE_PAYMENT,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> cashinSubmit({
    String? recipientNumber,
    double? amount,
    String? pin,
  }) async {
    var body = {
      "recipientNumber": recipientNumber,
      "amount": amount,
      "pin": pin,
    };
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.postData(
      AppConstants.CASH_IN,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> merchantPaymentSubmit({
    String? recipientNumber,
    double? amount,
    String? notificationNumber,
    String? purpose,
    String? pin,
  }) async {
    var body = {
      "recipientNumber": recipientNumber,
      "amount": amount,
      "notificationNumber": notificationNumber,
      "purpose": purpose,
      "pin": pin,
    };
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.postData(
      AppConstants.MERCHANT_PAYMENT,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  /// Submit Institution Payment
  Future<Response> institutionPaymentSubmit({
    String? regNo,
    String? numberOfMonth,
    String? shortName,
    String? pin,
    String? institutionCode,
    int? flow,
  }) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    var body;
    String url;

    if (flow == 1) {
      body = {
        "regNo": regNo,
        "numberOfMonth": numberOfMonth,
        "shortName": shortName,
        "pin": pin,
        "institutionCode": institutionCode,
      };
      url = AppConstants.TUITION_PAYMENT;
    } else if (flow == 2) {
      body = {
        "regNo": regNo,
        "billDate": numberOfMonth,
        "institutionCode": shortName,
        "pin": pin,
        "transactionId": institutionCode,
      };
      url = AppConstants.MAKE_TUITION_PAYMENT;
    }

    return await apiClient.postData(
      AppConstants.TUITION_PAYMENT,
      body,
      headers: {
        "msisdn": phonenumber,
        'Authorization': 'Bearer $token',
        "requestTime": DateTime.now().toString(),
        'Content-Type': 'application/json',
      },
    );
  }

  Future<Response> insurancePaymentSubmit({
    String? policyNo,
    String? code,
    double? amount,
    String? pin,
    String? policyType,
    String? notificationNumber,
  }) async {
    var body = {
      "policyNo": policyNo,
      "policyType": policyType ?? '',
      "code": code,
      "amount": amount,
      "pin": pin,
      "notificationNumber": notificationNumber,
    };
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.postData(
      AppConstants.INSURANCE_PAYMENT,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> b2bRefundSubmit({
    double? amount,
    String? pin,
    String? recipientNumber,
  }) async {
    var body = {
      "recipientNumber": recipientNumber,
      "amount": amount,
      "pin": pin,
    };
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.postData(
      AppConstants.B2b_REFUND,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> descoPostpaidSubmit({
    String? notificationNumber,
    String? billNumber,
    String? pin,
    String? transactionId,
    billAmount,
  }) async {
    var body = {
      "billNumber": billNumber,
      "notificationNumber": notificationNumber,
      "pin": pin,
      'billAmount': billAmount,
      "transactionId": transactionId,
    };
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.postData(
      AppConstants.DESCOPostPaidSumbit,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> descoPrepaidSubmit({
    String? notificationNumber,
    String? billNumber,
    String? amount,
    String? billType,
    String? transactionId,
    String? pin,
  }) async {
    var body = {
      "meterNumber": billNumber,
      "notificationNumber": notificationNumber,
      "billAmount": amount,
      "billType": billType,
      "transactionId": transactionId,
      "pin": pin,
    };

    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.postData(
      AppConstants.DESCOPrePaidSumbit,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  // Future<Response> nescoPrepaidSubmit(
  //     {String notificationNumber,
  //     String billNumber,
  //     String amount,
  //     String pin}) async {
  //   var body = {
  //     "meterNumber": billNumber,
  //     "notificationNumber": notificationNumber,
  //     "billAmount": amount,
  //     "pin": pin
  //   };
  //
  //   String token = sharedPreferences.getString(AppConstants.TOKEN);
  //   String phonenumber =
  //       sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);
  //   return await apiClient.postData(AppConstants.DESCOPrePaidSumbit, body,
  //       headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'});
  // }

  Future<Response> dpdcPostpaidSubmit({
    String? notificationNumber,
    String? accountNumber,
    String? trxId,
    // String locationCode,
    String? billMonth,
    String? pin,
  }) async {
    var body = {
      // "locationCode": locationCode,
      "billMonth": billMonth,
      "accountNumber": accountNumber,
      "transactionId": trxId,
      "notificationNumber": notificationNumber,
      "pin": pin,
    };

    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.postData(
      AppConstants.DPDCPostPaidSumbit,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> DPDCPrePaidFetch({
    String? customerNo,
    String? amount,
  }) async {
    var body = {"customerNo": customerNo, "amount": amount};
    // var body = {"customerNo": "20230611", "amount": "100"};

    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;

    return await apiClient.postData(
      AppConstants.DPDCPrepaidFetch,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> DPDCPrePaidSubmit({
    String? customerNo,
    String? billAmount,
    String? notificationNumber,
    String? transactionId,
    String? pin,
  }) async {
    var body = {
      "customerNo": customerNo,
      "billAmount": billAmount,
      "notificationNumber": notificationNumber,
      "billType": "DPDC",
      "transactionId": transactionId,
      "pin": pin,
    };

    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.postData(
      AppConstants.DPDCPrepaidSubmit,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  /// Polli Bidyut PrePaid Submit
  Future<Response> REBPrepaidSubmit({
    String? notificationNumber,
    String? meterNumber,
    String? amount,
    String? pin,
  }) async {
    var body = {
      "meterNumber": meterNumber,
      "notificationNumber": notificationNumber,
      "billAmount": amount,
      "pin": pin,
    };

    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;

    // With timeout ⏳
    // return await apiClient.postData(AppConstants.REBPrepaidSumbit, body,
    //     headers: {
    //       "msisdn": phonenumber,
    //       'Authorization': 'Bearer $token'
    //     }).timeout(const Duration(seconds: 90), onTimeout: () {
    //   return Response(
    //       body: jsonEncode({"message": "Request timeout"}), statusCode: 500);
    // });

    // Without timeout
    return await apiClient.postData(
      AppConstants.REBPrepaidSumbit,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  /// Get Polli Bidyut PrePaid Pending List
  Future<Response> getREBPrepaidPendingList() async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.getData(
      AppConstants.REBPrepaidPendingList,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  /// Retry Polli Bidyut PrePaid
  Future<Response> REBPrepaidRetry({required String transactionId}) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;

    // With timeout ⏳
    // return await apiClient.postData(
    //     AppConstants.REBPrepaidRetry + transactionId, {}, headers: {
    //   "msisdn": phonenumber,
    //   'Authorization': 'Bearer $token'
    // }).timeout(const Duration(seconds: 90), onTimeout: () {
    //   return Response(
    //       body: jsonEncode({"message": "Request timeout"}), statusCode: 500);
    // });

    // Without timeout
    return await apiClient.postData(
      AppConstants.REBPrepaidRetry + transactionId,
      {},
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  /// Get Polli Bidyut Prepaid Receipt
  Future<Response> REBPrepaidReceipt({required String trxId}) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.getData(
      AppConstants.REBPrepaidReceipt + trxId,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  /// Get BPDBPR Receipt
  Future<Response> BPDBPRReceipt({required String trxId}) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.getData(
      AppConstants.BPDBPRReceipt + trxId,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  /// Get DPDC PostPaid Receipt
  Future<Response> DPDCPostPaidReceipt({required String trxId}) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.getData(
      AppConstants.DPDCPostPaidReceipt + trxId,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  String getUserMobile() {
    return sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER) ?? "";
  }

  Future<Response> checkUserStatus(String phoneNumber, String operator) async {
    return await apiClient.postData(
      AppConstants.CUSTOMER_CHECK_URI + phoneNumber,
      {},
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
    );
  }

  Future<Response> InstitutionDueFetch({
    String? regNo,
    String? billDate,
    String? institutionCode,
  }) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;

    var body = {
      "regNo": regNo,
      "billDate": billDate,
      "institutionCode": institutionCode,
    };

    return await apiClient.postData(
      AppConstants.FETCH_TUITION_DETAILS,
      body,
      headers: {
        "msisdn": phonenumber,
        'Authorization': 'Bearer $token',
        "requestTime": DateTime.now().toString(),
        "Content-Type": "application/json",
      },
    );
  }

  Future<Response> DPDCDueFetch(
    String billMonth,
    String accountNumber,
    String notificationNumber,
  ) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;

    var body = {
      // "locationCode": locationCode,
      // "locationCode": 'F2',
      "billMonth": billMonth,
      // "billMonth": '202007',
      // "accountNumber": '35159718'
      "accountNumber": accountNumber,
      "notificationNumber": notificationNumber,
    };

    return await apiClient.postData(
      AppConstants.DPDCBILL_CHECK,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> DESCOPostPaidDueCheck(String meterNumber) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;

    // var querybody = {
    //   "billNo": '092017024405'
    //   // "billNo": meterNumber
    // };

    return await apiClient.postData(
      AppConstants.DESCOPostPaidBILL_CHECK + '?billNo=${meterNumber}',
      {},
      // query: querybody,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> NESCOPostPaidDueCheck(
    String meterNumber,
    int billMonth,
    int? billYear,
  ) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;

    var body = {
      "accountNo": meterNumber,
      "billMonth": billMonth,
      "billYear": billYear,
    };

    return await apiClient.postData(
      AppConstants.NESCOPostPaidBILL_CHECK,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> balanceCheck() async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.postData(
      AppConstants.BALANCE_CHECK,
      {},
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> fetchDSONumber() async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.getData(
      // AppConstants.DSO_NUMBER + '?UserNumber=880166912860',
      AppConstants.DSO_NUMBER + '?UserNumber=88${phonenumber}',
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> userType(number) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.getData(
      // AppConstants.DSO_NUMBER + '?UserNumber=880166912860',
      AppConstants.USER_TYPE + '?userNumber=88${number}',
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> fetchConfigData() async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.getData(
      // AppConstants.DSO_NUMBER + '?UserNumber=880166912860',
      AppConstants.CONFIG_DATA,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  /// This function is deprecated for api endpoint
  Future<Response> getBillInstitutions() async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phoneNumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.getData(
      AppConstants.GET_INSTITUTIONS,
      headers: {"msisdn": phoneNumber, 'Authorization': 'Bearer $token'},
    );
  }

  /// Get Institute Fee Charge.
  Future<Response> getInstitutionFeeCharge({
    required String toUserNumber,
    required String transactionType,
    required double amount,
  }) async {
    String token = sharedPreferences.getString(AppConstants.TOKEN)!;
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;

    var body = {
      "fromUserNumber": phonenumber,
      "toUserNumber": toUserNumber,
      "transactionType": transactionType,
      "amount": amount,
    };

    print(body);

    return await apiClient.postData(
      AppConstants.GET_INSTITUTION_FEE_CHARGE,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  /// Submit Dynamic Institution Payment
  Future<Response> dynamicInstitutionPaymentSubmit({
    required String amount,
    required String transactionId,
    required String pin,
  }) async {
    String token = sharedPreferences.getString(AppConstants.TOKEN)!;
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;

    var body = {"amount": amount, "transactionId": transactionId, "pin": pin};

    return await apiClient.postData(
      AppConstants.SUBMIT_INSTITUTE_PAYMENT,
      body,
      headers: {
        "msisdn": phonenumber,
        'Authorization': 'Bearer $token',
        "requestTime": DateTime.now().toString(),
        'Content-Type': 'application/json',
      },
    );
  }

  /// Get Bill Fee Charge.
  ///
  /// Currently, this function is used for getting bill fee charge for
  /// * Insurance Payment
  ///
  /// It can be used for Institution Fee Charge as well.
  ///
  /// In future, it can be used for other purposes as well.
  Future<Response> getBillFeeCharge({
    required String toUserNumber,
    required String transactionType,
    required double amount,
  }) async {
    String token = sharedPreferences.getString(AppConstants.TOKEN)!;
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;

    var body = {
      "fromUserNumber": phonenumber,
      "toUserNumber": toUserNumber,
      "transactionType": transactionType,
      "amount": amount,
    };

    print(body);

    return await apiClient.postData(
      AppConstants.BILL_CHARGE,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> getUtilities() async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phoneNumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.getData(
      AppConstants.GET_UTILITIES,
      headers: {
        "msisdn": phoneNumber,
        'Authorization': 'Bearer $token',
        "Accept-Language": AppConstants
            .languages[Get.find<LocalizationController>().selectedIndex]
            .languageCode!,
      },
    );
  }

  Future<Response> getInsuranceCompanies() async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phoneNumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.getData(
      AppConstants.GET_INSURANCE_COMPANIES,
      headers: {"msisdn": phoneNumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> fetchFeesAndCharges({
    int ChannelId = 4,
    String? FromUserNumber = null,
    String? ToUserNumber,
    String? TransactionType,
    double? Amount,
  }) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;

    var body = {
      "fromUserNumber": FromUserNumber == null ? phonenumber : FromUserNumber,
      "toUserNumber": ToUserNumber,
      "transactionType": TransactionType,
      "amount": Amount,
    };

    return await apiClient.postData(
      AppConstants.GETFEESANDCHARGES,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> getFeesAndCommission({
    String? FromUserNumber,
    String? ToUserNumber,
    String? TransactionType,
    double? Amount,
  }) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;

    FromUserNumber = FromUserNumber == null ? phonenumber : FromUserNumber;

    var body = {
      "FromUserNumber": "88" + phonenumber,
      "ToUserNumber": ToUserNumber,
      // "ToUserNumber": 8801622873320,
      "transactionType": TransactionType,
      "amount": Amount,
    };

    return await apiClient.postData(
      AppConstants.GET_FEES_AND_COMMISSION,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  /// Get Merchant info using QR Code
  Future<http.Response> getMerchantInfoFromQRCode({
    required String link,
  }) async {
    return await http.get(Uri.parse(link));
  }

  // Future<Response> nescoPrepaidConfirmBreakdown(meterNo, amount) async {
  //   String token = sharedPreferences.getString(AppConstants.TOKEN);
  //   String phonenumber =
  //       sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);
  //   return await apiClient.postData(
  //       AppConstants.DESCO_PREPAID_CONFIRMATION_BREAKDOWN +
  //           // '?meterNo=661120014510&amount=500',
  //           '?meterNo=${meterNo}&amount=${amount}',
  //       {},
  //       headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'});
  // }

  Future<Response> nescoPrepaidSubmit({
    String? notificationNumber,
    String? billNumber,
    String? transactionId,
    String? amount,
    String? pin,
  }) async {
    var body = {
      "meterNumber": null,
      "customerNumber": billNumber,
      "transactionId": transactionId,
      "notificationNumber": notificationNumber,
      "billAmount": amount,
      "pin": pin,
    };

    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.postData(
      AppConstants.NESCOPrePaidSumbit,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> nescoPostpaidGetDue(String meterNumber) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;

    // var querybody = {
    //   "billNo": '092017024405'
    //   // "billNo": meterNumber
    // };

    return await apiClient.postData(
      AppConstants.DESCOPostPaidBILL_CHECK + '?billNo=${meterNumber}',
      {},
      // query: querybody,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> BPDBPRSubmit({
    String? meterNumber,
    String? billAmount,
    String? notificationNumber,
    String? transactionId,
    String? pin,
  }) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;

    var body = {
      "notificationNumber": notificationNumber == ""
          ? phonenumber
          : notificationNumber,
      "meterNumber": meterNumber,
      "billAmount": billAmount,
      "pin": pin,
      "key4": transactionId,
    };

    return await apiClient.postData(
      AppConstants.BPDBPRBillSubmit,
      body,
      headers: {
        "msisdn": phonenumber,
        "requestTime": DateTime.now().toString(),
        'Authorization': 'Bearer $token',
      },
    );
  }

  Future<Response> fetchBPDBBill({
    required String meterNumber,
    required String billAmount,
    required String notificationNumber,
  }) async {
    String token = sharedPreferences.getString(AppConstants.TOKEN)!;
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;

    var body = {
      "meterNumber": meterNumber,
      "billAmount": billAmount,
      "notificationNumber": notificationNumber.isEmpty
          ? phonenumber
          : notificationNumber,
    };

    return await apiClient.postData(
      AppConstants.BPDBPRFetch,
      body,
      headers: {
        "msisdn": phonenumber,
        "requestTime": DateTime.now().toString(),
        'Authorization': 'Bearer $token',
      },
    );
  }

  Future<Response> nescoPostpaidSubmit({
    String? notificationNumber,
    String? billNumber,
    int? billMonth,
    int? billYear,
    int? billAmount,
    String? transactionId,
    String? pin,
  }) async {
    var body = {
      "accountNo": billNumber,
      "billMonth": billMonth,
      "billYear": billYear,
      "billAmount": billAmount,
      "transactionId": transactionId,
      "notificationNumber": notificationNumber,
      "pin": pin,
    };
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.postData(
      AppConstants.NESCOPostpaidBillSubmit,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  /// This function is called to get Wasa Bill Types
  List<DropdownMenuItem<String>> getEkPayBillTypes() {
    List<String> billTypes = ["Meter", "Non-Meter"];
    return billTypes.map((item) {
      return DropdownMenuItem<String>(
        value: item,
        child: Text(item, style: TextStyle(color: Colors.black)),
      );
    }).toList();
  }

  /// This function is called to get Ek Pay Bill Due Check
  Future<Response> EkPayDueCheck({
    String? billerType,
    String? billNo,
    String? billType,
    String? billMobileNo,
  }) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    billType == "Meter" ? billType = "M" : billType = "";
    var body = {};

    /// If Transaction type is Bakhrabad Gas (BAKHRE)
    if (int.parse(Get.parameters['trnsType']!) == TrnsType.BAKHRE.index) {
      body = {
        "billerType": billerType,
        "billAccountNo": billNo,
        "billType": billType,
        "billMobileNo": billMobileNo,
      };
    }
    /// Else if Transaction type is West Zone Post Paid (WZPDCE)
    else if (int.parse(Get.parameters['trnsType']!) == TrnsType.WZPDCE.index) {
      body = {"billerType": billerType, "billAccountNo": billNo};
    }
    /// If Transaction type is Jalalabad Gas (JALGE)
    else if (int.parse(Get.parameters['trnsType']!) == TrnsType.JALGE.index ||
        int.parse(Get.parameters['trnsType']!) == TrnsType.KGDCL.index) {
      body = {
        "billerType": billerType,
        "billAccountNo": billNo,
        "billMobileNo": billMobileNo,
      };
    }
    /// If Transaction type is Pacschimanchal Gas (PASGE)
    else if (int.parse(Get.parameters['trnsType']!) == TrnsType.PASGE.index) {
      body = {
        "billerType": billerType,
        "billAccountNo": billNo,
        "billMobileNo": billMobileNo,
      };
    }
    /// If Transaction type is Land Tax (LNTXE)
    else if (int.parse(Get.parameters['trnsType']!) == TrnsType.LNTXE.index) {
      body = {"billerType": billerType, "billAccountNo": billNo};
    }
    /// Else Transaction type is Dhaka WASA (WASADE), Khulna WASA (WASAKE)
    else {
      body = {
        "billerType": billerType,
        "billNo": billNo,
        // "billType": "UNIFIED",
        "billType": billType,
      };
    }

    return await apiClient.postData(
      AppConstants.EKPAY_BILL,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  /// Ek Pay Submit
  Future<Response> EkPaySubmit({
    String? billerType,
    String? billNo,
    String? billType,
    String? billMobileNo,
    String? billAmount,
    String? transactionId,
    String? fee,
    String? notificationNumber,
    String? pin,
  }) async {
    var body = {};

    /// If Transaction type is Bakhrabad Gas (BAKHRE)
    if (int.parse(Get.parameters['trnsType']!) == TrnsType.BAKHRE.index) {
      body = {
        "billerType": billerType,
        "billAccountNo": billNo,
        "billType": billType,
        "billMobileNo": billMobileNo,
        "billAmount": billAmount,
        "transactionId": transactionId,
        "notificationNumber": notificationNumber,
        "fee": fee,
        "pin": pin,
      };
    }
    /// Else Transaction type is Khulna WASA (WASAKE)
    else if (int.parse(Get.parameters['trnsType']!) == TrnsType.WASAKE.index) {
      body = {
        "billerType": billerType,
        "billNo": billNo,
        "billType": billType,
        "billAmount": billAmount,
        "transactionId": transactionId,
        "notificationNumber": notificationNumber,
        "fee": fee,
        "pin": pin,
      };
    }
    /// Else if Transaction type is West Zone Post Paid (WZPDCE)
    else if (int.parse(Get.parameters['trnsType']!) == TrnsType.WZPDCE.index) {
      body = {
        "billerType": billerType,
        "billAccountNo": billNo,
        "transactionId": transactionId,
        "notificationNumber": notificationNumber,
        "billAmount": billAmount,
        "pin": pin,
        "fee": fee,
      };
    }
    /// Else if Transaction type is Dhaka WASA (WASADE)
    else {
      body = {
        "billerType": billerType,
        "billNo": billNo,
        "transactionId": transactionId,
        "notificationNumber": notificationNumber,
        "billAmount": billAmount,
        "pin": pin,
        "fee": fee,
      };
    }
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.postData(
      AppConstants.EKPAY_PAYMENT,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  /// This function is called to get DPDC Post Paid Bill Months
  /// From previous 6 months to current month to next 6 months
  List<DropdownMenuItem<String>> getDPDCBillMonths() {
    // List<String> monthList = [];
    for (int i = -5; i < 7; i++) {
      var month = DateTime.now().month + i;
      var year;
      if (month < 1) {
        month = 12 + DateTime.now().month + i;
        year = DateTime.now().year - 1;
      } else if (month > 12) {
        month = month - 12;
        year = DateTime.now().year + 1;
      } else {
        year = DateTime.now().year;
      }
      String monthCode = (month).toString();
      if (monthCode.length == 1) monthCode = "0" + monthCode;
      Get.find<TrnsController>().billMonths.addEntries([
        MapEntry(
          year.toString() + monthCode,
          DateTimeUtil.months[month - 1] + " " + year.toString(),
        ),
      ]);
      // monthList.add(DateTimeUtil.months[month - 1] + " " + year.toString());
    }
    return Map<String, String>.from(
      Get.find<TrnsController>().billMonths,
    ).entries.map((entry) {
      return DropdownMenuItem<String>(
        value: entry.key,
        child: Text(
          entry.value.toString(),
          style: TextStyle(color: Colors.black),
        ),
      );
    }).toList();

    // return List<DropdownMenuItem<String>>.from(
    //     monthList.map((item) => DropdownMenuItem<String>(
    //           value: item.toString(),
    //           child: Text(
    //             item.toString(),
    //             style: TextStyle(color: Colors.black),
    //           ),
    //         )));
  }

  /// This function is called to get Bill Months
  /// From previous 6 months to current month to next 6 months
  List<DropdownMenuItem<String>> getBillMonths() {
    for (int i = -5; i < 7; i++) {
      var month = DateTime.now().month + i;
      var year;
      if (month < 1) {
        month = 12 + DateTime.now().month + i;
        year = DateTime.now().year - 1;
      } else if (month > 12) {
        month = month - 12;
        year = DateTime.now().year + 1;
      } else {
        year = DateTime.now().year;
      }
      String monthCode = (month).toString();

      if (monthCode.length == 1) monthCode = "0" + monthCode;
      Get.find<TrnsController>().billMonths.addEntries([
        MapEntry(
          monthCode + year.toString(),
          DateTimeUtil.months[month - 1] + " " + year.toString(),
        ),
      ]);
    }
    // Get.find<TrnsController>().billMonths.forEach((key, value) {
    //   print("Key: $key, Value: $value");
    // });

    return Map<String, String>.from(
      Get.find<TrnsController>().billMonths,
    ).entries.map((entry) {
      return DropdownMenuItem<String>(
        value: entry.key,
        child: Text(
          entry.value.toString(),
          style: TextStyle(color: Colors.black),
        ),
      );
    }).toList();
  }

  // Fetch REB Postpaid Bill details
  Future<Response> fetchREBPostpaidBill({
    String? billerId,
    String? notificationNumber,
  }) async {
    var body = {'billerId': billerId, "notificationNumber": notificationNumber};

    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;

    return await apiClient.postData(
      AppConstants.REBPostpaidBill,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  // Submit REB Postpaid
  Future<Response> REBPostpaidSubmit({
    String? billerId,
    String? transactionId,
    String? notificationNumber,
    String? pin,
  }) async {
    var body = {
      "billerId": billerId,
      "transactionId": transactionId,
      "notificationNumber": notificationNumber,
      "pin": pin,
    };

    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.postData(
      AppConstants.REBPostpaidSubmit,
      body,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  /// Get REB Postpaid Receipt
  Future<Response> REBPostpaidReceipt({required String trxId}) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.getData(
      AppConstants.REBPostpaidReceipt + trxId,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  /// Get DPDC Prepaid Receipt
  Future<Response> DPDCPrepaidReceipt({required String trxId}) async {
    String? token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber = sharedPreferences.getString(
      AppConstants.USER_MOBILE_NUMBER,
    )!;
    return await apiClient.getData(
      AppConstants.DPDCPrepaidReceipt + trxId,
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }
}

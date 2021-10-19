import 'package:flutter/foundation.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:mfs_agent/data/api/api_client.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TrnsRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  String getUserToken() {
    return sharedPreferences.getString(AppConstants.TOKEN) ?? "";
  }

  TrnsRepo({@required this.sharedPreferences, @required this.apiClient});

  Future<Response> getNidServicesList() async {
    String token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);
    return await apiClient.getData(AppConstants.NID_SERVICES_LIST,
        headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'});
  }

  Future<Response> getPaymentChange(
      {transactionType, amount, toUserNumber}) async {
    var body = {
      "fromUserNumber":
          sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER),
      "toUserNumber": toUserNumber,
      "transactionType": transactionType,
      "amount": amount
    };
    print(body);
    String token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);
    return await apiClient.postData(AppConstants.BILL_CHARGE, body,
        headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'});
  }

  Future<Response> nidFeePayment({
    String nidNo,
    String correctionType,
    String notificationNumber,
    String pin,
    int serviceType = 1,
  }) async {
    var body = {
      'nidNo': nidNo,
      'correctionType': correctionType,
      'notificationNumber': notificationNumber,
      'pin': pin,
      'serviceType': serviceType
    };
    String token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);
    return await apiClient.postData('nidfeesSubmit', body,
        headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'});
  }

  Future<Response> cashinSubmit(
      {String recipientNumber, double amount, String pin}) async {
    var body = {
      "recipientNumber": recipientNumber,
      "amount": amount,
      "pin": pin
    };
    String token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);
    return await apiClient.postData(AppConstants.CASH_IN, body,
        headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'});
  }

  Future<Response> institutionPaymentSubmit(
      {String regNo,
      String numberOfMonth,
      String shortName,
      String pin,
      String institutionCode}) async {
    var body = {
      "regNo": regNo,
      "numberOfMonth": numberOfMonth,
      "shortName": shortName,
      "pin": pin,
      "institutionCode": institutionCode
    };
    String token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);
    return await apiClient.postData(AppConstants.TUITION_PAYMENT, body,
        headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'});
  }

  Future<Response> insurancePaymentSubmit(
      {String policyNo,
      String code,
      double amount,
      String pin,
      String notificationNumber}) async {
    var body = {
      "policyNo": policyNo,
      "code": code,
      "amount": amount,
      "pin": pin,
      "notificationNumber": notificationNumber
    };
    String token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);
    return await apiClient.postData(AppConstants.INSURANCE_PAYMENT, body,
        headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'});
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

  Future<Response> DPDCDueFetch(
      String locationCode, String billMonth, String accountNumber) async {
    String token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);

    var body = {
      // "locationCode": locationCode,
      "locationCode": 'F2',
      // "billMonth": billMonth,
      "billMonth": '202007',
      "accountNumber": '35159718'
      // "accountNumber": accountNumber
    };

    return await apiClient.postData(AppConstants.DPDCBILL_CHECK, body,
        headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'});
  }

  Future<Response> DESCOPostPaidDueCheck(String meterNumber) async {
    String token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);

    var querybody = {
      // "billNo": '092017024405'
      "billNo": meterNumber
    };

    return await apiClient.postData(AppConstants.DESCOPostPaidBILL_CHECK, {},
        query: querybody,
        headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'});
  }

  Future<Response> paymentSubmit(
      {String recipientNumber,
      double amount,
      String notificationNumber,
      String purpose,
      String pin}) async {
    var body = {
      "recipientNumber": recipientNumber,
      "amount": amount,
      "notificationNumber": notificationNumber,
      "purpose": purpose,
      "pin": pin
    };
    String token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);
    return await apiClient.postData(AppConstants.PAYMENT, body,
        headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'});
  }

  Future<Response> balanceCheck() async {
    String token = sharedPreferences.getString(AppConstants.TOKEN);
    String phonenumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);
    return await apiClient.postData(
      AppConstants.BALANCE_CHECK,
      {},
      headers: {"msisdn": phonenumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> getBillInstitutions() async {
    String token = sharedPreferences.getString(AppConstants.TOKEN);
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);
    return await apiClient.getData(
      AppConstants.GET_INSTITUTIONS,
      headers: {"msisdn": phoneNumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> getUtilities() async {
    String token = sharedPreferences.getString(AppConstants.TOKEN);
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);
    return await apiClient.getData(
      AppConstants.GET_UTILITIES,
      headers: {"msisdn": phoneNumber, 'Authorization': 'Bearer $token'},
    );
  }

  Future<Response> getInsuranceCompanies() async {
    String token = sharedPreferences.getString(AppConstants.TOKEN);
    String phoneNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);
    return await apiClient.getData(
      AppConstants.GET_INSURANCE_COMPANIES,
      headers: {"msisdn": phoneNumber, 'Authorization': 'Bearer $token'},
    );
  }
}

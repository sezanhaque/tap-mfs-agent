import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/data/api/encrypted_query_payload.dart';
import 'package:agentapp/data/api/services/customer_onboarding_api_service.dart';
import 'package:agentapp/data/model/body/user_registration_status_request_param.dart';
import 'package:agentapp/data/model/response/user_registration_status_response.dart';
import 'package:agentapp/models/kyc_registration_request_model.dart';
import 'package:agentapp/models/nid_info_model.dart';
import 'package:agentapp/services/device_identifier_service.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CustomerOnboardingRepo {
  final ApiClient apiClient;
  final CustomerOnboardingApiService customerOnboardingApiService;
  final SharedPreferences sharedPreferences;

  CustomerOnboardingRepo({
    required this.apiClient,
    required this.customerOnboardingApiService,
    required this.sharedPreferences,
  });

  /// Customer registration-status lookup. Params travel as a typed
  /// [UserRegistrationStatusRequestParam] in `@Extras()`, so
  /// `PayloadEncryptionInterceptor` can encrypt them into a single `?data=`
  /// param on allowlisted endpoints.
  ///
  /// Throws [DioException] on a non-2xx / transport failure.
  Future<UserRegistrationStatusResponse> checkUserStatus(
    String phoneNumber,
  ) async {
    return await customerOnboardingApiService.getUserRegistrationStatus({
      kEncryptedQueryExtra: UserRegistrationStatusRequestParam(
        userNumber: phoneNumber,
      ),
    });
  }

  Future<Response> generateOtp(String deviceType, String phoneNumber) async {
    return await apiClient.postData(AppConstants.GENERATE_OTP_URI, {
      "serviceName": AppConstants.REGISTRATION_SERVICE_NAME,
      "deviceType": deviceType,
      "receiverInfo": phoneNumber,
    }, headers: {});
  }

  Future<Response> validateOtp(
    String otp,
    String? otpReferenceId,
    String phoneNumber,
  ) async {
    return await apiClient.postData(AppConstants.VALIDATE_OTP_URI, {
      "otp": otp,
      "otpReferenceId": otpReferenceId,
      "receiverInfo": phoneNumber,
    }, headers: {});
  }

  Future<Response> registerCustomerFirstStep(
    String token,
    String agentMobileNumber,
    String mobileNumber,
    String nid,
    String pin,
    String firstName,
    String lastName,
    String gender,
    String accountType,
    String dob,
    String occupation,
    String mno,
  ) async {
    var body = {
      "mobileNumber": mobileNumber,
      "nid": nid,
      "pin": base64.encode(utf8.encode(pin)),
      "firstName": firstName,
      "lastName": lastName,
      "gender": gender,
      "accountType": accountType,
      "dob": dob,
      "occupation": occupation,
      "mno": mno,
    };
    return await apiClient.postData(
      AppConstants.CUSTOMER_REGISTRATION_URI,
      body,
      headers: {"Authorization": "Bearer $token", 'msisdn': agentMobileNumber},
    );
  }

  String getAgentMobileNumber() {
    return sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER) ?? "";
  }

  String getUserMno() {
    return sharedPreferences.getString(AppConstants.USER_MNO) ?? "";
  }

  String getUserToken() {
    return sharedPreferences.getString(AppConstants.TOKEN) ?? "";
  }

  Future<Map<String, dynamic>> uploadNidPhotos(
    File nidFront,
    File nidBack,
    String customerPhoneNumber,
  ) async {
    var uri = Uri.parse(
      '${AppConstants.BASE_URL}${AppConstants.CUSTOMER_NID_UPLOAD_URI}',
    );

    // Preparing headers
    String token = sharedPreferences.getString(AppConstants.TOKEN)!;
    Map<String, String> headers = {
      "Accept": "application/json",
      'msisdn': sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!,
      "Authorization": "Bearer $token",
      'requestTime': DateTime.now().millisecondsSinceEpoch.toString(),
      'Content-Type': 'multipart/form-data',
    };

    // Building multipart form data
    var request = http.MultipartRequest('POST', uri)
      ..headers.addAll(headers)
      ..fields['isNewRegistration'] = 'false'
      ..fields['msisdn'] = customerPhoneNumber
      ..fields['purpose'] = 'None'
      ..fields['additional_information'] = 'None'
      ..files.add(await http.MultipartFile.fromPath('id_front', nidFront.path))
      ..files.add(await http.MultipartFile.fromPath('id_back', nidBack.path));

    print("Headers: ${request.headers}");
    print("Fields: ${request.fields}");
    print("Files: ${request.files}");

    // Send the request and get the streamed response
    http.StreamedResponse streamedResponse = await request.send();

    // Decode the response body
    String responseBody = await streamedResponse.stream
        .transform(utf8.decoder)
        .join();

    print('Decoded Response: $responseBody');

    Map<String, dynamic> responseMap = jsonDecode(responseBody);

    responseMap['statusCode'] = streamedResponse.statusCode;

    return responseMap;
  }

  /// Function to Submit Customer KYC Registration.
  // Future<Map<String, dynamic>> submitCustomerKycReg(
  //   NidInfoModel nidInfo,
  //   File selfieImage,
  //   String customerPhoneNumber,
  //   String nominee,
  //   String nomineeRelation,
  //   String? gender,
  //   String? occupation,
  // ) async {
  //   // Read bytes from the file object
  //   Uint8List bytes = await selfieImage.readAsBytes();
  //   String selfieToBase64 = base64.encode(bytes);
  //
  //   String token = sharedPreferences.getString(AppConstants.TOKEN)!;
  //
  //   Map<String, String> headers = {
  //     "Accept": "application/json",
  //     "Authorization": "Bearer $token",
  //     "deviceId": await DeviceIdentifierService.getId(),
  //     'msisdn': sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER)!,
  //     'requestTime': DateTime.now().millisecondsSinceEpoch.toString(),
  //     'Content-Type': 'multipart/form-data',
  //   };
  //
  //   var uri = Uri.parse(
  //     '${AppConstants.BASE_URL}${AppConstants.CUSTOMER_PHOTO_UPLOAD_URI}',
  //   );
  //
  //   var request = http.MultipartRequest("POST", uri);
  //
  //   //add headers
  //   request.headers.addAll(headers);
  //
  //   //adding params
  //   Map<String, String> fields = {};
  //   KycRegistrationRequestModel requestModel =
  //       KycRegistrationRequestModel.fromJson({
  //         'purpose': "None",
  //         'additional_information': "None",
  //         'nid_no': nidInfo.nidNo!,
  //         'dob': nidInfo.dob!,
  //         'applicant_name_ben': nidInfo.applicantNameBen!,
  //         'applicant_name_eng': nidInfo.applicantNameEng!,
  //         'father_name': nidInfo.fatherName!,
  //         'mother_name': nidInfo.motherName!,
  //         'spouse_name': nidInfo.spouseName!,
  //         'pres_address': nidInfo.address!,
  //         'perm_address': nidInfo.address!,
  //         'id_front_name': nidInfo.idFrontName!,
  //         'id_back_name': nidInfo.idBackName!,
  //         'gender': gender ?? "None",
  //         'profession': occupation ?? "None",
  //         'nominee': nominee,
  //         'nominee_relation': nomineeRelation,
  //         'mobile_number': customerPhoneNumber,
  //         'applicant_photo': selfieToBase64,
  //       });
  //
  //   fields.addAll(requestModel.toJson());
  //
  //   request.fields.addAll(fields);
  //
  //   http.StreamedResponse streamedResponse = await request.send();
  //
  //   // Decode the response body
  //   String responseBody = await streamedResponse.stream
  //       .transform(utf8.decoder)
  //       .join();
  //
  //   print('Decoded Response: $responseBody');
  //
  //   Map<String, dynamic> responseMap = jsonDecode(responseBody);
  //
  //   responseMap['statusCode'] = streamedResponse.statusCode;
  //
  //   return responseMap;
  // }

  Future<Response> submitCustomerKycReg(
    NidInfoModel nidInfo,
    File selfieImage,
    String customerPhoneNumber,
    String nominee,
    String nomineeRelation,
    String? gender,
    String? occupation,
  ) async {
    // Read selfie image and convert to Base64
    Uint8List bytes = await selfieImage.readAsBytes();
    String selfieToBase64 = base64.encode(bytes);

    final body = {
      'purpose': "None",
      'additional_information': "None",
      'nid_no': nidInfo.nidNo!,
      'dob': nidInfo.dob!,
      'applicant_name_ben': nidInfo.applicantNameBen!,
      'applicant_name_eng': nidInfo.applicantNameEng!,
      'father_name': nidInfo.fatherName!,
      'mother_name': nidInfo.motherName!,
      'spouse_name': nidInfo.spouseName!,
      'pres_address': nidInfo.address!,
      'perm_address': nidInfo.address!,
      'id_front_name': nidInfo.idFrontName!,
      'id_back_name': nidInfo.idBackName!,
      'gender': gender ?? "None",
      'profession': occupation ?? "None",
      'nominee': nominee,
      'nominee_relation': nomineeRelation,
      'mobile_number': customerPhoneNumber,
      'applicant_photo': selfieToBase64,
    };

    return await apiClient.postData(
      AppConstants.CUSTOMER_PHOTO_UPLOAD_URI,
      body,
    );
  }

  List<DropdownMenuItem<String>> getGenderList() {
    List<String> genderValues = ["Male", "Female", "Other"];
    return genderValues.map((item) {
      return DropdownMenuItem<String>(
        value: item,
        child: Text(item, style: TextStyle(color: Colors.black)),
      );
    }).toList();
  }

  List<DropdownMenuItem<String>> getOccupationList() {
    List<String> occupationValues = [
      "Farmer",
      "Businessman",
      "Self Employed",
      "Govt Service",
      "Private Service",
      "Housewife",
      "Student",
      "Retired Person",
      "Landlord",
      "Army",
      "Navy",
      "Air Force",
      "BGB",
      "Police",
      "Others",
    ];
    return occupationValues.map((item) {
      return DropdownMenuItem<String>(
        value: item,
        child: Text(item, style: TextStyle(color: Colors.black)),
      );
    }).toList();
  }
}

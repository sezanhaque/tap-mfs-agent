import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/models/nid_info_model.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CustomerOnboardingRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  CustomerOnboardingRepo({
    required this.apiClient,
    required this.sharedPreferences,
  });

  Future<Response> checkUserStatus(String phoneNumber) async {
    return await apiClient.getData(
      "${AppConstants.CUSTOMER_REG_CHECK_URI}$phoneNumber",
      headers: {},
    );
  }

  Future<Response> generateOtp(String deviceType, String phoneNumber) async {
    return await apiClient.postData(
      AppConstants.GENERATE_OTP_URI,
      {
        "serviceName": AppConstants.REGISTRATION_SERVICE_NAME,
        "deviceType": deviceType,
        "receiverInfo": phoneNumber,
      },
      headers: {},
    );
  }

  Future<Response> validateOtp(
      String otp, String? otpReferenceId, String phoneNumber) async {
    return await apiClient.postData(
      AppConstants.VALIDATE_OTP_URI,
      {
        "otp": otp,
        "otpReferenceId": otpReferenceId,
        "receiverInfo": phoneNumber
      },
      headers: {},
    );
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
      headers: {
        "Authorization": "Bearer $token",
        'msisdn': agentMobileNumber,
      },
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

  Future<http.StreamedResponse> uploadNidPhotos(
    File nidFront,
    File nidBack,
    String token,
    String agentPhoneNumber,
    String customerPhoneNumber,
  ) async {
    var uri = Uri.parse(
        '${AppConstants.BASE_URL}${AppConstants.CUSTOMER_NID_UPLOAD_URI}');

    var request = new http.MultipartRequest("POST", uri);

    var nidFrontStream = new http.ByteStream(
      Stream.castFrom(nidFront.openRead()),
    );

    var nidBackStream = new http.ByteStream(
      Stream.castFrom(nidBack.openRead()),
    );

    var nidFrontLength = await nidFront.length();
    var nidBackLength = await nidBack.length();

    Map<String, String> headers = {
      "Accept": "application/json",
      /*"Authorization": "Bearer $token",
      'msisdn': agentPhoneNumber,*/
      'requestTime': DateTime.now().millisecondsSinceEpoch.toString(),
      'Content-Type': 'multipart/form-data',
    };

    var nidFrontMultipart = new http.MultipartFile(
      'id_front',
      nidFrontStream,
      nidFrontLength,
      filename: basename(nidFront.path),
    );

    var nidBackMultipart = new http.MultipartFile(
      'id_back',
      nidBackStream,
      nidBackLength,
      filename: basename(nidBack.path),
    );

    request.files.add(nidFrontMultipart);
    request.files.add(nidBackMultipart);

    request.headers.addAll(headers);

    request.fields['isNewRegistration'] = 'false';
    request.fields['msisdn'] = customerPhoneNumber;
    request.fields['purpose'] = 'None';
    request.fields['additional_information'] = 'None';

    var response = await request.send();

    print("nid header => " + request.headers.toString());
    print("nid fields => " + request.fields.toString());

    return response;
  }

  // Future<http.StreamedResponse> uploadCustomerPhotoWithData(
  //   NidInfoModel nidInfo,
  //   File selfieImage,
  //   String token,
  //   String agentPhoneNumber,
  //   String customerPhoneNumber,
  //   String nominee,
  //   String nomineeRelation,
  // ) async {
  //   // final bytes = File(selfieImage.path).readAsBytesSync();
  //   // String selfie_to_base64 = base64Encode(bytes);

  //   // Read bytes from the file object
  //   // Uint8List _bytes = await selfieImage.readAsBytes();
  //   // String selfie_to_base64 = base64.encode(_bytes);

  //   var selfieFileStream = new http.ByteStream(
  //     Stream.castFrom(selfieImage.openRead()),
  //   );

  //   var length = await selfieImage.length();

  //   Map<String, String> headers = {
  //     "Accept": "application/json",
  //     "Authorization": "Bearer $token",
  //     'msisdn': agentPhoneNumber,
  //     'requestTime': DateTime.now().millisecondsSinceEpoch.toString(),
  //     'Content-Type': 'multipart/form-data',
  //   };

  //   var uri = Uri.parse(
  //       '${AppConstants.BASE_URL}${AppConstants.CUSTOMER_PHOTO_UPLOAD_URI}');

  //   var request = new http.MultipartRequest("POST", uri);

  //   var multipart = new http.MultipartFile(
  //     'applicant_photo',
  //     selfieFileStream,
  //     length,
  //     filename: basename(selfieImage.path),
  //   );

  //   // add file to multipart
  //   request.files.add(multipart);

  //   //add headers
  //   request.headers.addAll(headers);

  //   //adding params
  //   Map<String, String> _fields = Map();
  //   if (nidInfo != null)
  //     _fields.addAll(<String, String>{
  //       'purpose': "None",
  //       'additional_information': "None",
  //       'nid_no': nidInfo.nidNo ?? "",
  //       'dob': nidInfo.dob ?? "",
  //       'applicant_name_ben': nidInfo.applicantNameBen ?? "",
  //       'applicant_name_eng': nidInfo.applicantNameEng ?? "",
  //       'father_name': nidInfo.fatherName ?? "",
  //       'mother_name': nidInfo.motherName ?? "",
  //       'spouse_name': nidInfo.spouseName ?? "",
  //       'pres_address': nidInfo.address ?? "",
  //       'perm_address': nidInfo.address ?? "",
  //       'id_front_name': nidInfo.idFrontName ?? "",
  //       'id_back_name': nidInfo.idBackName ?? "",
  //       'gender': "",
  //       'profession': "",
  //       'nominee': nominee,
  //       'nominee_relation': nomineeRelation,
  //       'mobile_number': customerPhoneNumber,
  //       // 'applicant_photo': selfie_to_base64,
  //     });

  //   request.fields.addAll(_fields);

  //   var response = await request.send();

  //   return response;
  // }

  Future<Response> uploadCustomerPhotoWithData(
    NidInfoModel? nidInfo,
    File selfieImage,
    String token,
    String agentPhoneNumber,
    String customerPhoneNumber,
    String nominee,
    String nomineeRelation,
  ) async {
    // Read bytes from the file object
    Uint8List _bytes = await selfieImage.readAsBytes();
    String selfie_to_base64 = base64.encode(_bytes);

    Map<String, String> headers = {
      "Accept": "application/json",
      "Authorization": "Bearer $token",
      'msisdn': agentPhoneNumber,
      'requestTime': DateTime.now().millisecondsSinceEpoch.toString(),
      'Content-Type': 'multipart/form-data',
    };

    //adding params
    Map<String, String> body = Map();
    if (nidInfo != null) {
      body = {
        'purpose': "None",
        'additional_information': "None",
        'nid_no': nidInfo.nidNo ?? "",
        'dob': nidInfo.dob ?? "",
        'applicant_name_ben': nidInfo.applicantNameBen ?? "",
        'applicant_name_eng': nidInfo.applicantNameEng ?? "",
        'father_name': nidInfo.fatherName ?? "",
        'mother_name': nidInfo.motherName ?? "",
        'spouse_name': nidInfo.spouseName ?? "",
        'pres_address': nidInfo.address ?? "",
        'perm_address': nidInfo.address ?? "",
        'id_front_name': nidInfo.idFrontName ?? "",
        'id_back_name': nidInfo.idBackName ?? "",
        'gender': "",
        'profession': "",
        'nominee': nominee,
        'nominee_relation': nomineeRelation,
        'mobile_number': customerPhoneNumber,
        'applicant_photo': selfie_to_base64,
      };
    } else
      body = {};

    return await apiClient.postData(
      AppConstants.CUSTOMER_PHOTO_UPLOAD_URI,
      body,
      headers: headers,
    );
  }

  List<DropdownMenuItem<String>> getGenderList() {
    List<String> genderValues = ["Male", "Female", "Other"];
    return genderValues.map((item) {
      return DropdownMenuItem<String>(
        value: item,
        child: Text(
          item,
          style: TextStyle(color: Colors.black),
        ),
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
      "Others"
    ];
    return occupationValues.map((item) {
      return DropdownMenuItem<String>(
        value: item,
        child: Text(
          item,
          style: TextStyle(color: Colors.black),
        ),
      );
    }).toList();
  }
}

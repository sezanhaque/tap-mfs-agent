import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:http/http.dart' as http;
import 'package:mfs_agent/data/api/api_client.dart';
import 'package:mfs_agent/models/nid_info_model.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CustomerOnboardingRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  CustomerOnboardingRepo({
    @required this.apiClient,
    @required this.sharedPreferences,
  });

  Future<Response> checkUserStatus(String phoneNumber, String operator) async {
    return await apiClient
        .postData(AppConstants.CUSTOMER_CHECK_URI, {}, query: {
      "msisdn": phoneNumber,
      /*"operator": operator,*/
    });
  }

  Future<Response> generateOtp(String deviceType, String phoneNumber) async {
    return await apiClient.postData(AppConstants.GENERATE_OTP_URI, {
      "serviceName": AppConstants.REGISTRATION_SERVICE_NAME,
      "deviceType": deviceType,
      "receiverInfo": phoneNumber,
    });
  }

  Future<Response> validateOtp(
      String otp, String otpReferenceId, String phoneNumber) async {
    return await apiClient.postData(AppConstants.VALIDATE_OTP_URI, {
      "otp": otp,
      "otpReferenceId": otpReferenceId,
      "receiverInfo": phoneNumber
    });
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
    return await apiClient.postData(
      AppConstants.CUSTOMER_REGISTRATION_URI,
      {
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
      },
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
      File nidFront, File nidBack, String token, String userPhoneNumber) async {
    var nidFrontStream = new http.ByteStream(Stream.castFrom(
        nidFront.openRead())); //DelegatingStream.typed(imageFile.openRead())
    var nidBackStream =
        new http.ByteStream(Stream.castFrom(nidBack.openRead()));

    // get file length
    var length = await nidFront.length();
    var length2 = await nidBack.length();

    Map<String, String> headers = {
      "Accept": "application/json",
      "Authorization": "Bearer $token",
      'msisdn': userPhoneNumber,
      'requestTime': DateTime.now().millisecondsSinceEpoch.toString(),
      'Content-Type': 'multipart/form-data',
    };

    var uri =
        Uri.parse('${AppConstants.BASE_URL}${AppConstants.NID_UPLOAD_URI}');

    // create multipart request
    var request = new http.MultipartRequest("POST", uri);

    // multipart that takes file
    var nidFrontMultipart = new http.MultipartFile(
      'id_front',
      nidFrontStream,
      length,
      filename: basename(nidFront.path),
    );
    var nidBackMultipart = new http.MultipartFile(
      'id_back',
      nidBackStream,
      length2,
      filename: basename(nidBack.path),
    );

    // add file to multipart
    request.files.add(nidFrontMultipart);
    request.files.add(nidBackMultipart);

    //add headers
    request.headers.addAll(headers);

    //adding params
    request.fields['isNewRegistration'] = 'false';
    request.fields['msisdn'] = userPhoneNumber;
    // request.fields['lastName'] = 'efg';

    // send
    var response = await request.send();

    print("nid header => " + request.headers.toString());
    print("nid fields => " + request.fields.toString());
    //print("nid response => " + await response.stream.bytesToString());

    return response;
  }

  Future<http.StreamedResponse> uploadSelfie(NidInfoModel nidInfo,
      File selfieImage, String token, String userPhoneNumber) async {
    var selfieFileStream = new http.ByteStream(Stream.castFrom(
        selfieImage.openRead())); //DelegatingStream.typed(imageFile.openRead())

    // get file length
    var length = await selfieImage.length();

    Map<String, String> headers = {
      "Accept": "application/json",
      "Authorization": "Bearer $token",
      'msisdn': userPhoneNumber,
      'requestTime': DateTime.now().millisecondsSinceEpoch.toString(),
      'Content-Type': 'multipart/form-data',
    };

    var uri =
        Uri.parse('${AppConstants.BASE_URL}${AppConstants.SELFIE_UPLOAD_URI}');

    // create multipart request
    var request = new http.MultipartRequest("POST", uri);

    // multipart that takes file
    var multipart = new http.MultipartFile(
      'applicant_photo',
      selfieFileStream,
      length,
      filename: basename(selfieImage.path),
    );

    // add file to multipart
    request.files.add(multipart);

    //add headers
    request.headers.addAll(headers);

    //adding params
    Map<String, String> _fields = Map();
    if (nidInfo != null)
      _fields.addAll(<String, String>{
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
        'profession': "Agent",
        'nominee': "Bruce Wayne",
        'nominee_relation': "D/K",
        'mobile_number': userPhoneNumber,
      });

    request.fields.addAll(_fields);
    // send
    var response = await request.send();

    print("selfie header => " + request.headers.toString());
    print("selfie fields => " + request.fields.toString());
    //print("selfie response => " + await response.stream.bytesToString());

    return response;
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

  List<DropdownMenuItem<String>> getShopTypes() {
    List<String> shopTypes = ["Shop Type 1", "Shop Type 2", "Shop Type 3"];
    return shopTypes.map((item) {
      return DropdownMenuItem<String>(
        value: item,
        child: Text(
          item,
          style: TextStyle(color: Colors.black),
        ),
      );
    }).toList();
  }

  List<DropdownMenuItem<String>> getDivisionList() {
    List<String> divisionList = [
      "Barisal",
      "Chattogram",
      "Dhaka",
      "Khulna",
      "Mymensingh",
      "Rajshahi",
      "Rangpur",
      "Sylhet"
    ];
    return divisionList.map((item) {
      return DropdownMenuItem<String>(
        value: item,
        child: Text(
          item,
          style: TextStyle(color: Colors.black),
        ),
      );
    }).toList();
  }

  List<DropdownMenuItem<String>> getDistrictList() {
    List<String> divisionList = [
      "Barisal",
      "Chattogram",
      "Dhaka",
      "Khulna",
      "Mymensingh",
      "Rajshahi",
      "Rangpur",
      "Sylhet"
    ];
    return divisionList.map((item) {
      return DropdownMenuItem<String>(
        value: item,
        child: Text(
          item,
          style: TextStyle(color: Colors.black),
        ),
      );
    }).toList();
  }

  List<DropdownMenuItem<String>> getUpazillaList() {
    List<String> divisionList = [
      "Barisal",
      "Chattogram",
      "Dhaka",
      "Khulna",
      "Mymensingh",
      "Rajshahi",
      "Rangpur",
      "Sylhet"
    ];
    return divisionList.map((item) {
      return DropdownMenuItem<String>(
        value: item,
        child: Text(
          item,
          style: TextStyle(color: Colors.black),
        ),
      );
    }).toList();
  }

  List<DropdownMenuItem<String>> getUnionList() {
    List<String> divisionList = [
      "Barisal",
      "Chattogram",
      "Dhaka",
      "Khulna",
      "Mymensingh",
      "Rajshahi",
      "Rangpur",
      "Sylhet"
    ];
    return divisionList.map((item) {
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

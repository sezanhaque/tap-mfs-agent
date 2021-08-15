import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:http/http.dart' as http;
import 'package:mfs_agent/data/api/api_client.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RegistrationRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  RegistrationRepo({
    @required this.apiClient,
    @required this.sharedPreferences,
  });

  Future<Response> registerUser(
    String mobileNumber,
    String pin,
    String firstName,
    String lastName,
    String gender,
    String accountType,
    String occupation,
    String mno,
  ) async {
    return await apiClient.postData(
      AppConstants.REGISTRATION_URI,
      {
        "mobileNumber": mobileNumber,
        "pin": base64.encode(utf8.encode(pin)),
        "firstName": firstName,
        "lastName": lastName,
        "gender": gender,
        "accountType": accountType,
        "occupation": occupation,
        "mno": mno,
      },
    );
  }

  String getUserMobileNumber() {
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
    http.MultipartRequest request = http.MultipartRequest('POST',
        Uri.parse('${AppConstants.BASE_URL}${AppConstants.NID_UPLOAD_URI}'));

    request.headers.addAll(<String, String>{
      'Authorization': 'Bearer $token',
      'msisdn': userPhoneNumber,
      'requestTime': DateTime.now().millisecondsSinceEpoch.toString(),
      'Content-Type': 'multipart/form-data',
    });

    if (nidFront != null && nidBack != null) {
      request.files.add(
        http.MultipartFile(
          'id_front',
          nidFront.readAsBytes().asStream(),
          nidFront.lengthSync(),
          filename: 'id_front', /*nidFront.path.split('/').last*/
        ),
      );

      request.files.add(
        http.MultipartFile(
          'id_back',
          nidBack.readAsBytes().asStream(),
          nidBack.lengthSync(),
          filename: 'id_back', /*nidBack.path.split('/').last*/
        ),
      );
    }
    Map<String, String> _fields = Map();
    _fields.addAll(<String, String>{
      /*'_method': 'put',*/
      'isNewRegistration': 'true',
      'msisdn': userPhoneNumber,
    });
    request.fields.addAll(_fields);
    http.StreamedResponse response = await request.send();
    return response;
  }
}

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/models/nid_info_model.dart';
import 'package:agentapp/models/reg_other_info_model.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/date_time_util.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RegistrationRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  RegistrationRepo({
    @required this.apiClient,
    @required this.sharedPreferences,
  });

  /*Future<Response> registerUser(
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
  }*/

  Future<http.StreamedResponse> uploadNidPhotos(
      File nidFront, File nidBack, String userPhoneNumber) async {
    var nidFrontStream = new http.ByteStream(Stream.castFrom(
        nidFront.openRead())); //DelegatingStream.typed(imageFile.openRead())
    var nidBackStream =
        new http.ByteStream(Stream.castFrom(nidBack.openRead()));

    // get file length
    var length = await nidFront.length();
    var length2 = await nidBack.length();

    Map<String, String> headers = {
      "Accept": "application/json",
      /*"Authorization": "Bearer $token",*/
      'msisdn': userPhoneNumber,
      'requestTime': DateTime.now().millisecondsSinceEpoch.toString(),
      'Content-Type': 'multipart/form-data',
    };

    var uri = Uri.parse(
        '${AppConstants.BASE_URL}${AppConstants.AGENT_NID_UPLOAD_URI}');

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
    request.fields['isNewRegistration'] = 'true';
    request.fields['msisdn'] = userPhoneNumber;
    request.fields['purpose'] = 'None';
    request.fields['additional_information'] = 'None';

    // send
    var response = await request.send();

    print("nid header => " + request.headers.toString());
    print("nid fields => " + request.fields.toString());
    print("nid response => " + response.statusCode.toString());

    return response;
  }

  Future<http.StreamedResponse> uploadData(
    NidInfoModel nidInfo,
    File tradeLicImage,
    File tinImage,
    File shopImage,
    File selfieImage,
    String gender,
    String token,
    String userPhoneNumber,
    String pin,
    String mno,
    String nominee,
    String nomineeRelation,
    RegOtherInfo otherInfo,
  ) async {
    Map<String, String> headers = {
      "Accept": "application/json",
      /*"Authorization": "Bearer $token",*/
      'msisdn': userPhoneNumber,
      'requestTime': DateTime.now().millisecondsSinceEpoch.toString(),
      'Content-Type': 'multipart/form-data',
    };

    var uri =
        Uri.parse('${AppConstants.BASE_URL}${AppConstants.REG_AGENT_URI}');

    var request = new http.MultipartRequest("POST", uri);

    var tradeStream =
        new http.ByteStream(Stream.castFrom(tradeLicImage.openRead()));
    var tinStream = new http.ByteStream(Stream.castFrom(tinImage.openRead()));
    var shopStream = new http.ByteStream(Stream.castFrom(shopImage.openRead()));
    var selfieStream =
        new http.ByteStream(Stream.castFrom(selfieImage.openRead()));

    var tradeLength = await tradeLicImage.length();
    var tinLength = await tinImage.length();
    var shopLength = await shopImage.length();
    var selfieLength = await selfieImage.length();

    var tradeMultipart = new http.MultipartFile(
      'trade_license',
      tradeStream,
      tradeLength,
      filename: basename(tradeLicImage.path),
    );

    var tinMultipart = new http.MultipartFile(
      'tin_certificate',
      tinStream,
      tinLength,
      filename: basename(tinImage.path),
    );

    var shopMultipart = new http.MultipartFile(
      'agent_shop_image',
      shopStream,
      shopLength,
      filename: basename(shopImage.path),
    );

    var agentSelfieMultipart = new http.MultipartFile(
      'agent_selfie',
      selfieStream,
      selfieLength,
      filename: basename(selfieImage.path),
    );

    Map<String, String> _fields = Map();
    if (nidInfo != null)
      _fields.addAll(<String, String>{
        'agent_number': userPhoneNumber,
        'nid_no': nidInfo.nidNo ?? "",
        'nid_dob': DateTimeUtil.formatDate(
          nidInfo.dob,
          DateTimeUtil.DATE_FORMAT_1,
          DateTimeUtil.DATE_FORMAT_2,
        ),
        'nid_name_en': nidInfo.applicantNameEng ?? "",
        'nid_name_bn': nidInfo.applicantNameBen ?? "",
        'nid_father_name': nidInfo.fatherName ?? "",
        'nid_mother_name': nidInfo.motherName ?? "",
        'nid_present_address': nidInfo.address ?? "",
        'nid_front_image_name': nidInfo.idFrontName ?? "",
        'nid_back_image_name': nidInfo.idBackName ?? "",
        'agent_gender': gender ?? "",
        'agent_nominee': nominee ?? "",
        'agent_nominee_relation': nomineeRelation ?? "",
        'shop_name': otherInfo.shopName ?? "",
        'shop_type': otherInfo.shopType ?? "",
        'division': otherInfo.division ?? "",
        'district': otherInfo.district ?? "",
        'upazila': otherInfo.upazilla ?? "",
        'union': otherInfo.unionName ?? "",
        'nid_spouse_name': nidInfo.spouseName ?? "",
        'agent_first_name': "",
        'agent_last_name': "",
        'agent_wallet_pin': base64.encode(utf8.encode(pin)),
        'agent_occupation': "Business",
        'agent_operator_name': mno ?? "",
        'agent_trade_license_number': otherInfo.tradeLicenceNumber ?? "",
        'agent_tin_number': otherInfo.tinNumber ?? "",
      });

    request.headers.addAll(headers);
    request.files.add(tradeMultipart);
    request.files.add(tinMultipart);
    request.files.add(shopMultipart);
    request.files.add(agentSelfieMultipart);
    request.fields.addAll(_fields);

    print("document header => " + request.headers.toString());
    print("document fields => " + request.fields.toString());
    print("document files => " + request.files.toString());

    var response = await request.send();

    print("document response => " + response.statusCode.toString());

    return response;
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

  void setRegDone(bool isRegDone) {
    sharedPreferences.setBool(AppConstants.FIRST_REG_DONE, isRegDone);
  }
}

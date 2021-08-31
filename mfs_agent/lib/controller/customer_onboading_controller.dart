import 'dart:convert';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:mfs_agent/data/api/api_checker.dart';
import 'package:mfs_agent/data/model/response/response_model.dart';
import 'package:mfs_agent/data/repository/customer_onboarding_repo.dart';
import 'package:mfs_agent/models/nid_info_model.dart';
import 'package:mfs_agent/models/reg_other_info_model.dart';
import 'package:mfs_agent/view/commonComponents/custom_snackbar.dart';

class CustomerOnboardingController extends GetxController
    implements GetxService {
  final CustomerOnboardingRepo repository;
  List<CameraDescription> cameras;

  CustomerOnboardingController({@required this.repository});

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  var mobileNumber = "".obs;
  var mobileNumberValidationError = "".obs;
  var shouldShowError = false.obs;

  var pin = "".obs;
  var obscurePin = true.obs;

  var mno = "";

  var otpReferenceId = "";

  var name = "";
  var gender = "";
  var occupation = "";

  bool agreedToTerms = false;
  bool isExistingUser;

  var isCameraInProcess = false.obs;
  File nidFrontImageFile;
  File nidBackImageFile;
  File selfieImageFile;
  File tradeLicenseImageFile;
  File tinImageFile;
  File shopImageFile;

  var isTlSelectedFromGallery = false.obs;
  var isTlSelectedFromCamera = false.obs;
  var isTinSelectedFromGallery = false.obs;
  var isTinSelectedFromCamera = false.obs;
  var isShopSelectedFromGallery = false.obs;
  var isShopSelectedFromCamera = false.obs;

  NidInfoModel nidInfoModel;
  RegOtherInfo regOtherInfo = new RegOtherInfo();

  Future<ResponseModel> checkUserStatus(
      String phoneNUmber, String operator) async {
    _isLoading = true;
    update();
    Response response = await repository.checkUserStatus(phoneNUmber, operator);
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      isExistingUser = response.body["userStatus"];
      responseModel = ResponseModel(true, 'successful');
    } else {
      responseModel = ResponseModel(false, response.statusText);
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  Future<ResponseModel> generateOtp(
      String deviceType, String phoneNumber) async {
    _isLoading = true;
    update();
    Response response = await repository.generateOtp(deviceType, phoneNumber);
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      /*userStatusRepo.saveUserToken(response.body["token"]);
      await userStatusRepo.updateToken();*/
      otpReferenceId = response.body["otpReferenceId"];
      responseModel = ResponseModel(true, 'successful');
    } else {
      responseModel = ResponseModel(false, response.body["message"]);
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  Future<ResponseModel> validateOtp(
      String otp, String otpReferenceId, String phoneNumber) async {
    _isLoading = true;
    update();
    Response response =
        await repository.validateOtp(otp, otpReferenceId, phoneNumber);
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      /*userStatusRepo.saveUserToken(response.body["token"]);
      await userStatusRepo.updateToken();*/
      responseModel = ResponseModel(true, 'successful');
    } else {
      responseModel = ResponseModel(false, response.body["message"]);
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  Future<ResponseModel> registerUserFirstStep(
    String mobileNumber,
    String pin,
    String firstName,
    String lastName,
    String gender,
    String accountType,
    String occupation,
    String mno,
  ) async {
    _isLoading = true;
    update();
    Response response = await repository.registerUser(
      mobileNumber,
      pin,
      firstName,
      lastName,
      gender,
      accountType,
      occupation,
      mno,
    );
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      responseModel = ResponseModel(true, 'successful');
    } else {
      responseModel = ResponseModel(false, response.statusText);
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  String getUserMobileNumber() {
    return repository.getUserMobileNumber();
  }

  String getUserMno() {
    return repository.getUserMno();
  }

  String getUserToken() {
    return repository.getUserToken();
  }

  Future<bool> uploadNidPhotos() async {
    _isLoading = true;
    update();

    http.StreamedResponse response = await repository.uploadNidPhotos(
      nidFrontImageFile,
      nidBackImageFile,
      getUserToken(),
      getUserMobileNumber(),
    );

    _isLoading = false;

    bool _isSuccess;
    if (response.statusCode == 200) {
      Map map = jsonDecode(await response.stream.bytesToString());
      try {
        nidInfoModel = NidInfoModel.fromJson(map["data"]);
      } catch (e) {
        print(e);
      }
      String message = map["message"];
      showCustomSnackBar(message, isError: false);
      _isSuccess = true;
    } else {
      ApiChecker.checkApi(Response(
          statusCode: response.statusCode,
          statusText: '${response.statusCode} ${response.reasonPhrase}'));
      _isSuccess = false;
    }
    update();
    return _isSuccess;
  }

  Future<bool> uploadSelfiePhoto() async {
    _isLoading = true;
    update();

    http.StreamedResponse response = await repository.uploadSelfie(
      nidInfoModel,
      selfieImageFile,
      getUserToken(),
      getUserMobileNumber(),
    );

    _isLoading = false;

    bool _isSuccess;
    if (response.statusCode == 200) {
      Map map = jsonDecode(await response.stream.bytesToString());
      try {
        String message = map["message"];
        showCustomSnackBar(message, isError: false);
      } catch (e) {
        print(e);
      }

      _isSuccess = true;
    } else {
      ApiChecker.checkApi(Response(
          statusCode: response.statusCode,
          statusText: '${response.statusCode} ${response.reasonPhrase}'));
      _isSuccess = false;
    }
    update();
    return _isSuccess;
  }

  List<DropdownMenuItem<String>> getGenderList() {
    return repository.getGenderList();
  }

  List<DropdownMenuItem<String>> getShopTypes() {
    return repository.getShopTypes();
  }

  List<DropdownMenuItem<String>> getDivisionList() {
    return repository.getDivisionList();
  }

  List<DropdownMenuItem<String>> getDistrictList() {
    return repository.getDistrictList();
  }

  List<DropdownMenuItem<String>> getUpazillaList() {
    return repository.getUpazillaList();
  }

  List<DropdownMenuItem<String>> getUnionList() {
    return repository.getUnionList();
  }

  bool isMobileNumberValid() {
    String pattern = r'\+?(88)?0?1[56789][0-9]{8}\b';
    RegExp regExp = new RegExp(pattern);

    if (mobileNumber.value.length != 11 ||
        !regExp.hasMatch(mobileNumber.value)) {
      mobileNumberValidationError.value = 'mobile_number_error_msg'.tr;
      shouldShowError.value = true;
      return false;
    }
    mobileNumberValidationError.value = "";
    shouldShowError.value = false;
    return true;
  }

  void toggleAgreeToTerms() {
    agreedToTerms = agreedToTerms ? false : true;
    update();
  }

  void agreeToTerms(bool value) {
    agreedToTerms = value;
    update();
  }

  String getGenderValue() {
    var newValue;
    if (gender == null || gender.isEmpty)
      newValue = "";
    else if (gender == "Male")
      newValue = "M";
    else if (gender == "Female")
      newValue = "F";
    else
      newValue = "O";

    return newValue;
  }
}

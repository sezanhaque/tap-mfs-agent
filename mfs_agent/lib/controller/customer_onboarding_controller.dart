import 'dart:convert';
import 'dart:io';

import 'package:agentapp/data/api/api_checker.dart';
import 'package:agentapp/data/model/response/response_model.dart';
import 'package:agentapp/data/repository/customer_onboarding_repo.dart';
import 'package:agentapp/models/nid_info_model.dart';
import 'package:agentapp/models/reg_other_info_model.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/app_enums.dart';
import 'package:agentapp/util/date_time_util.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CustomerOnboardingController extends GetxController
    implements GetxService {
  final CustomerOnboardingRepo repository;
  final SharedPreferences sharedPreferences;
  List<CameraDescription> cameras;

  CustomerOnboardingController(
      {@required this.repository, @required this.sharedPreferences});

  bool _isLoading = false;

  bool get isLoading => _isLoading;
  bool agreedToTerms = false;

  var customerMobileNumber = "".obs;
  var mobileNumberValidationError = "".obs;
  var shouldShowError = false.obs;
  var apiResponseMessage = ""; //to show api error while uploading photo
  TextEditingController customerMobileNumberController;
  var pin = "".obs;
  var obscurePin = true.obs;

  var mno = "";

  var otpReferenceId = "";

  var name = "";
  var lastName = "";
  var gender = "Male";
  var occupation = "";
  var nominee = "";
  var nomineeRelation = "";

  CustomerStatus customerFlag = CustomerStatus.Default;

  var isCameraInProcess = false.obs;
  File nidFrontImageFile;
  File nidBackImageFile;
  File customerImageFile;
  File tradeLicenseImageFile;
  File tinImageFile;
  File shopImageFile;

  var isTlSelectedFromGallery = false.obs;
  var isTlSelectedFromCamera = false.obs;
  var isTinSelectedFromGallery = false.obs;
  var isTinSelectedFromCamera = false.obs;
  var isShopSelectedFromGallery = false.obs;
  var isShopSelectedFromCamera = false.obs;

  NidInfoModel nidInfoModel = new NidInfoModel();
  RegOtherInfo regOtherInfo = new RegOtherInfo();

  Future<ResponseModel> checkUserStatus() async {
    _isLoading = true;
    update();
    Response response = await repository.checkUserStatus(
      customerMobileNumber.value,
    );
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      customerFlag = getCustomerFlag(response);
      responseModel = ResponseModel(true, response.toString() ?? 'Successful');
    } else {
      responseModel =
          ResponseModel(false, response.body["message"] ?? "Failed!");
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  Future<ResponseModel> generateOtp(String deviceType) async {
    _isLoading = true;
    update();
    Response response =
        await repository.generateOtp(deviceType, customerMobileNumber.value);
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      otpReferenceId = response.body["otpReferenceId"];
      responseModel =
          ResponseModel(true, response.body["message"] ?? 'Successful');
    } else {
      responseModel = ResponseModel(false, response?.statusText ?? "Failed!");
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  Future<ResponseModel> validateOtp() async {
    _isLoading = true;
    update();
    Response response = await repository.validateOtp(
        pin.value, otpReferenceId, customerMobileNumber.value);
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      /*userStatusRepo.saveUserToken(response.body["token"]);
      await userStatusRepo.updateToken();*/
      responseModel =
          ResponseModel(true, response.body["message"] ?? 'Successful');
    } else {
      responseModel = ResponseModel(false, response?.statusText ?? "Failed!");
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  Future<ResponseModel> registerCustomer() async {
    _isLoading = true;
    update();
    String firstName;
    String lastName;

    try {
      firstName = name;
      lastName = this.lastName;
    } catch (e) {
      firstName = name;
      lastName = "";
    }
    Response response = await repository.registerCustomerFirstStep(
      getUserToken(),
      getAgentMobileNumber(),
      customerMobileNumber.value,
      "",
      "1234",
      //the default pin is 1234, will be reset from server
      firstName,
      lastName,
      getGenderValue(),
      "GENERAL",
      DateTimeUtil.formatDateToString(
        DateTime.now(),
        DateTimeUtil.DATE_FORMAT_1,
      ),
      occupation,
      mno,
    );
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      responseModel = ResponseModel(true, 'Successful');
    } else {
      responseModel =
          ResponseModel(false, response.body["message"] ?? "Failed!");
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  String getAgentMobileNumber() {
    return repository.getAgentMobileNumber();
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
      getAgentMobileNumber(),
      customerMobileNumber.value,
    );

    _isLoading = false;

    bool _isSuccess;
    Map map = jsonDecode(await response.stream.bytesToString());
    print("Customer NID response after decode => " + map.toString());

    try {
      apiResponseMessage = map["message"];
    } catch (e) {
      print(e);
    }

    if (response.statusCode == 200) {
      try {
        nidInfoModel = NidInfoModel.fromJson(map["data"]);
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

  // Future<bool> uploadCustomerPhotoWithData() async {
  //   _isLoading = true;
  //   update();

  //   http.StreamedResponse response =
  //       await repository.uploadCustomerPhotoWithData(
  //     nidInfoModel,
  //     customerImageFile,
  //     getUserToken(),
  //     getAgentMobileNumber(),
  //     customerMobileNumber.value,
  //     nominee,
  //     nomineeRelation,
  //   );

  //   _isLoading = false;

  //   bool _isSuccess;
  //   Map map = jsonDecode(await response.stream.bytesToString());
  //   print("document response after decode => " + map.toString());

  //   try {
  //     apiResponseMessage = map["message"];
  //   } catch (e) {
  //     print(e);
  //   }

  //   if (response.statusCode == 200) {
  //     _isSuccess = true;
  //   } else {
  //     ApiChecker.checkApi(Response(
  //         statusCode: response.statusCode,
  //         statusText: '${response.statusCode} ${response.reasonPhrase}'));
  //     _isSuccess = false;
  //   }
  //   update();
  //   return _isSuccess;
  // }

  Future<bool> uploadCustomerPhotoWithData() async {
    _isLoading = true;
    update();

    Response response = await repository.uploadCustomerPhotoWithData(
      nidInfoModel,
      customerImageFile,
      getUserToken(),
      getAgentMobileNumber(),
      customerMobileNumber.value,
      nominee,
      nomineeRelation,
    );

    _isLoading = false;

    bool _isSuccess;
    // Map map = jsonDecode(await response.stream.bytesToString());
    // print("document response after decode => " + map.toString());
    ResponseModel responseModel;

    // try {
    //   apiResponseMessage = map["message"];
    // } catch (e) {
    //   print(e);
    // }

    if (response.statusCode == 200) {
      _isSuccess = true;
    } else {
      ApiChecker.checkApi(Response(
          statusCode: response.statusCode,
          statusText: '${response.statusCode}'));
      _isSuccess = false;
    }
    update();
    return _isSuccess;
  }

  List<DropdownMenuItem<String>> getGenderList() {
    return repository.getGenderList();
  }

  List<DropdownMenuItem<String>> getOccupationList() {
    return repository.getOccupationList();
  }

  bool isMobileNumberValid() {
    String pattern = r'\+?(88)?0?1[3456789][0-9]{8}\b';
    RegExp regExp = new RegExp(pattern);

    if (customerMobileNumber.value.length != 11 ||
        !regExp.hasMatch(customerMobileNumber.value)) {
      mobileNumberValidationError.value = 'mobile_number_error_msg'.tr;
      shouldShowError.value = true;
      return false;
    }
    mobileNumberValidationError.value = "";
    shouldShowError.value = false;
    return true;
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

  bool isPinValid() {
    return pin.value != null && pin.value.length == 4;
  }

  bool isOtpValid() {
    return pin.value != null && pin.value.length == 6;
  }

  bool isOtherInputsValid() {
    if (name.isBlank) {
      showCustomSnackBar('first_name_empty_error'.tr);
      return false;
    }
    if (lastName.isBlank) {
      showCustomSnackBar('last_name_empty_error'.tr);
      return false;
    }
    if (gender.isBlank) {
      showCustomSnackBar('gender_empty_error'.tr);
      return false;
    }
    if (occupation.isBlank) {
      showCustomSnackBar('occupation_empty_error'.tr);
      return false;
    }
    return true;
  }

  bool isNomineeInputsValid() {
    if (nominee.isBlank) {
      showCustomSnackBar('nominee_empty_error'.tr);
      return false;
    }
    if (nomineeRelation.isBlank) {
      showCustomSnackBar('nominee_relation_empty_error'.tr);
      return false;
    }
    return true;
  }

  CustomerStatus getCustomerFlag(Response<dynamic> response) {
    String status = response.body["RegistrationStatus"].toString();
    String userType = response.body["UserType"].toString();
    print("Status of customer ---> $status");
    print("Status of customer ---> $userType");

    if (status == "EKYCCOMPLETED")
      return CustomerStatus.ExistingWithKyc;
    else if (status == "EKYCNOTCOMPLETED") {
      if (userType.toLowerCase() == "user")
        return CustomerStatus.ExistingWithoutKyc;
      else
        return CustomerStatus.InvalidUserType;
    } else if (status == "NOTFOUND")
      return CustomerStatus.NewUser;
    else
      return CustomerStatus.Default;
  }

  void resetData() {
    _isLoading = false;

    customerMobileNumber = "".obs;
    mobileNumberValidationError = "".obs;
    shouldShowError = false.obs;
    apiResponseMessage = ""; //to show api error while uploading photo
    pin = "".obs;
    obscurePin = true.obs;

    mno = "";
    customerFlag = CustomerStatus.Default;
    otpReferenceId = "";

    name = "";
    gender = "Male";
    occupation = "";
    nominee = "";
    nomineeRelation = "";

    isCameraInProcess = false.obs;
    nidFrontImageFile = null;
    nidBackImageFile = null;
    customerImageFile = null;
    tradeLicenseImageFile = null;
    tinImageFile = null;
    shopImageFile = null;

    isTlSelectedFromGallery = false.obs;
    isTlSelectedFromCamera = false.obs;
    isTinSelectedFromGallery = false.obs;
    isTinSelectedFromCamera = false.obs;
    isShopSelectedFromGallery = false.obs;
    isShopSelectedFromCamera = false.obs;

    nidInfoModel = null;
    regOtherInfo = new RegOtherInfo();
  }

  void toggleAgreeToTerms() {
    agreedToTerms = agreedToTerms ? false : true;
    update();
  }

  void agreeToTerms(bool value) {
    agreedToTerms = value;
    update();
  }

  String getTermsUrl() {
    var languageCode = sharedPreferences.getString(AppConstants.LANGUAGE_CODE);
    if (languageCode == "bn")
      return AppConstants.CUSOMER_REG_TERMS_BN;
    else
      return AppConstants.CUSOMER_REG_TERMS_EN;
  }
}

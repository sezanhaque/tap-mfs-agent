import 'dart:convert';
import 'dart:io';

import 'package:agentapp/data/model/response/response_model.dart';
import 'package:agentapp/data/model/response/user_registration_status_response.dart';
import 'package:agentapp/data/repository/customer_onboarding_repo.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/models/kyc_registration_response_model.dart';
import 'package:agentapp/models/nid_info_model.dart';
import 'package:agentapp/models/reg_other_info_model.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/app_enums.dart';
import 'package:agentapp/util/date_time_util.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:camera/camera.dart';
import 'package:dio/dio.dart' show DioException;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helper/route_helper.dart';

class CustomerOnboardingController extends GetxController
    implements GetxService {
  final CustomerOnboardingRepo repository;
  final SharedPreferences sharedPreferences;
  List<CameraDescription>? cameras;

  CustomerOnboardingController({
    required this.repository,
    required this.sharedPreferences,
  });

  bool _isLoading = false;

  bool get isLoading => _isLoading;
  bool? agreedToTerms = false;

  var customerMobileNumber = "".obs;
  var mobileNumberValidationError = "".obs;
  var shouldShowError = false.obs;
  String? apiResponseMessage = ""; //to show api error while uploading photo
  TextEditingController? customerMobileNumberController;
  var pin = "".obs;
  var obscurePin = true.obs;

  var mno = "";

  String? otpReferenceId = "";

  var name = "";
  var lastName = "";
  var gender = "Male";
  var occupation = "";
  var nominee = "";
  var nomineeRelation = "";

  CustomerStatus customerFlag = CustomerStatus.Default;

  var isCameraInProcess = false.obs;
  File? nidFrontImageFile;
  File? nidBackImageFile;
  File? customerImageFile;
  File? tradeLicenseImageFile;
  File? tinImageFile;
  File? shopImageFile;

  var isTlSelectedFromGallery = false.obs;
  var isTlSelectedFromCamera = false.obs;
  var isTinSelectedFromGallery = false.obs;
  var isTinSelectedFromCamera = false.obs;
  var isShopSelectedFromGallery = false.obs;
  var isShopSelectedFromCamera = false.obs;

  NidInfoModel? nidInfoModel = NidInfoModel();
  RegOtherInfo regOtherInfo = RegOtherInfo();

  Future<ResponseModel> checkUserStatus() async {
    _isLoading = true;
    update();
    ResponseModel responseModel;
    try {
      final UserRegistrationStatusResponse status = await repository
          .checkUserStatus(customerMobileNumber.value);
      customerFlag = getCustomerFlag(status);
      responseModel = ResponseModel(true, status.message ?? 'Successful');
    } on DioException catch (e) {
      final dynamic body = e.response?.data;
      responseModel = ResponseModel(
        false,
        body is Map && body['message'] is String
            ? body['message'] as String
            : (e.response?.statusMessage ?? e.message ?? 'Failed!'),
        statusCode: e.response?.statusCode ?? 0,
      );
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  Future<ResponseModel> generateOtp(String deviceType) async {
    _isLoading = true;
    update();
    Response response = await repository.generateOtp(
      deviceType,
      customerMobileNumber.value,
    );
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      otpReferenceId = response.body["otpReferenceId"];
      responseModel = ResponseModel(
        true,
        response.body["message"] ?? 'Successful',
      );
    } else {
      responseModel = ResponseModel(false, response.statusText ?? "Failed!");
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  Future<ResponseModel> validateOtp() async {
    _isLoading = true;
    update();
    Response response = await repository.validateOtp(
      pin.value,
      otpReferenceId,
      customerMobileNumber.value,
    );
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      /*userStatusRepo.saveUserToken(response.body["token"]);
      await userStatusRepo.updateToken();*/
      responseModel = ResponseModel(
        true,
        response.body["message"] ?? 'Successful',
      );
    } else {
      responseModel = ResponseModel(false, response.statusText ?? "Failed!");
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  Future<void> registerCustomer() async {
    _isLoading = true;
    update();

    try {
      Response response = await repository.registerCustomerFirstStep(
        getUserToken(),
        getAgentMobileNumber(),
        customerMobileNumber.value,
        "",
        "1234",
        //the default pin is 1234, will be reset from server
        name,
        lastName,
        getGenderValue(),
        "GENERAL",
        DateTimeUtil.formatDateToString(date: DateTime.now()),
        occupation,
        mno,
      );
      _isLoading = false;
      update();
      if (response.statusCode == 200) {
        Get.offNamed(
          RouteHelper.getCustomerRegNidCameraRoute(
            AppConstants.REG_IMAGE_TYPE_NID_FRONT,
          ),
        );
      } else {
        String errorMessage = getResponseMessage(response);
        // backend may nest a JSON-encoded {"message": ...} inside message
        try {
          errorMessage = jsonDecode(errorMessage)['message'] ?? errorMessage;
        } catch (_) {}

        showCustomSnackBar(errorMessage);
      }
    } catch (e) {
      showCustomSnackBar('something_went_wrong'.tr);
    } finally {
      _isLoading = false;
      update();
    }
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

    try {
      Map<String, dynamic> response = await repository.uploadNidPhotos(
        nidFrontImageFile!,
        nidBackImageFile!,
        customerMobileNumber.value,
      );

      int statusCode = response['statusCode'];

      if (statusCode == 200 && response['status'] == 'success') {
        Map<String, dynamic> data = response['data'];
        nidInfoModel = NidInfoModel.fromJson(data);

        _isLoading = false;
        update();
        return true;
      } else {
        apiResponseMessage = response["message"] ?? "something_went_wrong".tr;
      }

      _isLoading = false;
      update();
      return false;
    } catch (e) {
      print(e);
      apiResponseMessage = "something_went_wrong".tr;

      _isLoading = false;
      update();
      return false;
    }
  }

  /// Function to Submit Customer KYC Registration.
  ///
  /// returns [bool]
  Future<bool> submitCustomerKycReg() async {
    _isLoading = true;
    update();

    try {
      Response response = await repository.submitCustomerKycReg(
        nidInfoModel!,
        customerImageFile!,
        customerMobileNumber.value,
        nominee,
        nomineeRelation,
        gender,
        occupation,
      );

      // Dio already decodes JSON, so body is a Map here
      final dynamic body = response.body;

      if (response.statusCode == 200 &&
          body is Map &&
          body['status'] == 'success') {
        apiResponseMessage = KycRegistrationResponseModel.fromJson(
          Map<String, dynamic>.from(body),
        ).message;

        _isLoading = false;
        update();
        return true;
      } else {
        apiResponseMessage = getResponseMessage(response);
      }

      _isLoading = false;
      update();
      return false;
    } catch (e) {
      print(e);
      apiResponseMessage = "something_went_wrong".tr;

      _isLoading = false;
      update();
      return false;
    }
  }

  List<DropdownMenuItem<String>> getGenderList() {
    return repository.getGenderList();
  }

  List<DropdownMenuItem<String>> getOccupationList() {
    return repository.getOccupationList();
  }

  bool isMobileNumberValid() {
    String pattern = r'\+?(88)?0?1[3456789][0-9]{8}\b';
    RegExp regExp = RegExp(pattern);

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
    String newValue;
    if (gender.isEmpty) {
      newValue = "";
    } else if (gender == "Male") {
      newValue = "M";
    } else if (gender == "Female") {
      newValue = "F";
    } else {
      newValue = "O";
    }

    return newValue;
  }

  bool isPinValid() {
    return pin.value.length == 4;
  }

  bool isOtpValid() {
    return pin.value.length == 6;
  }

  bool isOtherInputsValid() {
    if (name.isBlank!) {
      showCustomSnackBar('first_name_empty_error'.tr);
      return false;
    }
    if (lastName.isBlank!) {
      showCustomSnackBar('last_name_empty_error'.tr);
      return false;
    }
    if (gender.isBlank!) {
      showCustomSnackBar('gender_empty_error'.tr);
      return false;
    }
    if (occupation.isBlank!) {
      showCustomSnackBar('occupation_empty_error'.tr);
      return false;
    }
    return true;
  }

  bool isNomineeInputsValid() {
    if (nominee.isBlank!) {
      showCustomSnackBar('nominee_empty_error'.tr);
      return false;
    }
    if (nomineeRelation.isBlank!) {
      showCustomSnackBar('nominee_relation_empty_error'.tr);
      return false;
    }
    return true;
  }

  CustomerStatus getCustomerFlag(UserRegistrationStatusResponse response) {
    String status = response.registrationStatus.toString();
    String userType = response.userType.toString();
    print("Status of customer ---> $status");
    print("Status of customer ---> $userType");

    if (status == "EKYCCOMPLETED") {
      return CustomerStatus.ExistingWithKyc;
    } else if (status == "EKYCNOTCOMPLETED") {
      if (userType.toLowerCase() == "user") {
        return CustomerStatus.ExistingWithoutKyc;
      } else {
        return CustomerStatus.InvalidUserType;
      }
    } else if (status == "NOTFOUND") {
      return CustomerStatus.NewUser;
    } else {
      return CustomerStatus.Default;
    }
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
    regOtherInfo = RegOtherInfo();
  }

  void toggleAgreeToTerms() {
    agreedToTerms = agreedToTerms! ? false : true;
    update();
  }

  void agreeToTerms(bool? value) {
    agreedToTerms = value;
    update();
  }

  String getTermsUrl() {
    var languageCode = sharedPreferences.getString(AppConstants.LANGUAGE_CODE);
    if (languageCode == "bn") {
      return AppConstants.CUSTOMER_REG_TERMS_BN;
    } else {
      return AppConstants.CUSTOMER_REG_TERMS_EN;
    }
  }
}

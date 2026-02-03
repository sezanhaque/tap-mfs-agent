import 'dart:io';

import 'package:agentapp/data/model/response/response_model.dart';
import 'package:agentapp/data/repository/customer_onboarding_repo.dart';
import 'package:agentapp/models/kyc_registration_response_model.dart';
import 'package:agentapp/models/liveness/liveness_response.dart';
import 'package:agentapp/models/nid_info_model.dart';
import 'package:agentapp/models/reg_other_info_model.dart';
import 'package:agentapp/services/liveness_handler.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/app_enums.dart';
import 'package:agentapp/util/date_time_util.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:camera/camera.dart';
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
  String? applicantPhoto; //base64 string from liveness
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

  /// Reference ID for the liveness verification session
  String referenceId = "";

  // Liveness verification result
  LivenessResponse? livenessResponse;

  Future<ResponseModel> checkUserStatus() async {
    _isLoading = true;
    update();
    Response response = await repository.checkUserStatus(
      customerMobileNumber.value,
    );
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      customerFlag = getCustomerFlag(response);
      responseModel = ResponseModel(true, response.toString());
    } else {
      responseModel = ResponseModel(
        false,
        response.body["message"] ?? "Failed!",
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
      DateTimeUtil.formatDateToString(date: DateTime.now()),
      occupation,
      mno,
    );
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      responseModel = ResponseModel(true, 'Successful');
    } else {
      responseModel = ResponseModel(
        false,
        response.body["message"] ?? "Failed!",
      );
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

    try {
      Map<String, dynamic> response = await repository.uploadNidPhotos(
        nidFrontImageFile!,
        nidBackImageFile!,
        customerMobileNumber.value,
      );

      int statusCode = response['statusCode'];
      Map<String, dynamic> data = response['data'];

      if (statusCode == 200 && response['status'] == 'success') {
        referenceId = data['referenceId'] ?? "";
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
      Map<String, dynamic> response = await repository.submitCustomerKycReg(
        nidInfoModel!,
        applicantPhoto!,
        referenceId,
        customerMobileNumber.value,
        nominee,
        nomineeRelation,
        gender,
        occupation,
      );

      String code = response['code'];
      if (code == '111') {
        apiResponseMessage = response["message"] ?? "something_went_wrong".tr;

        _isLoading = false;
        update();
        return false;
      }

      int statusCode = response['statusCode'];

      if (statusCode == 200 && response['status'] == 'success') {
        KycRegistrationResponseModel responseModel =
            KycRegistrationResponseModel.fromJson(response);
        apiResponseMessage = responseModel.message;
        print(responseModel.message);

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

  /// Performs liveness verification for customer registration
  ///
  /// Returns `true` if verification is successful and rawResponse is obtained,
  /// `false` otherwise (error message already shown via snackbar)
  Future<bool> performLivenessVerification() async {
    // Validate nominee inputs first
    // if (!isNomineeInputsValid()) {
    //   return false;
    // }

    try {
      String language = getLanguageCode();

      // Start liveness verification
      final livenessResult = await LivenessHandler.start(
        apiKey: AppConstants.LIVENESS_API_KEY,
        referenceId: referenceId,
        mobileNumber: customerMobileNumber.value,
        voiceEnabled: true,
        language: language,
      );

      // Check if verification was successful
      if (livenessResult.match == true &&
          livenessResult.livenessOk == true &&
          livenessResult.rawResponse != null) {
        debugPrint(
          'Liveness verification successful. Raw response: ${livenessResult.rawResponse}',
        );

        // Extract and store the captured image (base64)
        final capturedImage = livenessResult.rawResponse?.body?.image;

        if (capturedImage != null && capturedImage.isNotEmpty) {
          // Store the image in nidInfoModel for KYC submission
          applicantPhoto = capturedImage;

          debugPrint(
            'Applicant photo extracted from liveness response (${capturedImage.length} chars)',
          );
        } else {
          debugPrint('Warning: Liveness image is null or empty');
        }

        return true;
      } else {
        // Verification failed - error already shown to user via snackbar in LivenessHandler
        debugPrint(
          'Liveness verification failed: match=${livenessResult.match}, '
          'livenessOk=${livenessResult.livenessOk}, error=${livenessResult.error}',
        );
        return false;
      }
    } on LivenessException catch (e) {
      // Error already shown to user via snackbar in LivenessHandler
      debugPrint('Liveness exception: ${e.code} - ${e.message}');
      return false;
    } catch (e) {
      debugPrint('Unexpected error during liveness verification: $e');
      showCustomSnackBar('liveness_error_unknown'.tr, isError: true);
      return false;
    }
  }

  /// Gets the current language code for liveness SDK
  String getLanguageCode() {
    var languageCode = sharedPreferences.getString(AppConstants.LANGUAGE_CODE);
    debugPrint('Liveness language code: $languageCode');
    return languageCode ?? 'en';
  }

  /// Handler for NID Details button press
  ///
  /// Performs liveness verification and submits KYC registration if successful
  void onNIDDetailsPressed() async {
    final bool livenessCheck = await performLivenessVerification();

    if (livenessCheck) {
      final bool isSuccess = await submitCustomerKycReg();

      if (isSuccess) {
        Get.offNamed(RouteHelper.getCustomerRegSecondStepCompleteRoute());
      } else {
        Get.offNamed(
          RouteHelper.getTechnicalErrorRoute(
            apiResponseMessage ?? "something_went_wrong".tr,
            'please_try_again'.tr,
            AppConstants.CUST_REG_PHOTO_STEP,
          ),
        );
        apiResponseMessage = "";
      }
    } else {
      debugPrint('Liveness verification: $livenessCheck.');
    }
  }

  CustomerStatus getCustomerFlag(Response<dynamic> response) {
    String status = response.body["RegistrationStatus"].toString();
    String userType = response.body["UserType"].toString();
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
    livenessResponse = null;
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

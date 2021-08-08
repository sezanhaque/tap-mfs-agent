import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/data/model/response/response_model.dart';
import 'package:mfs_agent/data/repository/sign_in_repo.dart';
import 'package:mfs_agent/data/repository/user_status_repo.dart';

class SignInController extends GetxController implements GetxService {
  final SignInRepo signinRepo;

  SignInController({@required this.signinRepo});

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  var mobileNumber = "".obs;
  var mobileNumberValidationError = "".obs;
  var shouldShowError = false.obs;

  var otpReferenceId = "";

  bool agreedToTerms = false;
  bool isExistingUser;

  // Future<ResponseModel> checkUserStatus(
  //     String phoneNUmber, String operator) async {
  //   _isLoading = true;
  //   update();
  //   Response response =
  //       await userStatusRepo.checkUserStatus(phoneNUmber, operator);
  //   ResponseModel responseModel;
  //   if (response.statusCode == 200) {
  //     isExistingUser = response.body["userStatus"];
  //     saveUserMobileNumber();
  //     /*userStatusRepo.saveUserToken(response.body["token"]);
  //     await userStatusRepo.updateToken();*/
  //     responseModel = ResponseModel(true, 'successful');
  //   } else {
  //     responseModel = ResponseModel(false, response.statusText);
  //   }
  //   _isLoading = false;
  //   update();
  //   return responseModel;
  // }

  // Future<ResponseModel> generateOtp(
  //     String deviceType, String phoneNumber) async {
  //   _isLoading = true;
  //   update();
  //   Response response =
  //       await userStatusRepo.generateOtp(deviceType, phoneNumber);
  //   ResponseModel responseModel;
  //   if (response.statusCode == 200) {
  //     /*userStatusRepo.saveUserToken(response.body["token"]);
  //     await userStatusRepo.updateToken();*/
  //     otpReferenceId = response.body["otpReferenceId"];
  //     responseModel = ResponseModel(true, 'successful');
  //   } else {
  //     responseModel = ResponseModel(false, response.body["message"]);
  //   }
  //   _isLoading = false;
  //   update();
  //   return responseModel;
  // }

  // Future<ResponseModel> validateOtp(
  //     String otp, String otpReferenceId, String phoneNumber) async {
  //   _isLoading = true;
  //   update();
  //   Response response =
  //       await userStatusRepo.validateOtp(otp, otpReferenceId, phoneNumber);
  //   ResponseModel responseModel;
  //   if (response.statusCode == 200) {
  //     /*userStatusRepo.saveUserToken(response.body["token"]);
  //     await userStatusRepo.updateToken();*/
  //     responseModel = ResponseModel(true, 'successful');
  //   } else {
  //     responseModel = ResponseModel(false, response.body["message"]);
  //   }
  //   _isLoading = false;
  //   update();
  //   return responseModel;
  // }

  // Future<void> updateToken() async {
  //   await userStatusRepo.updateToken();
  // }

  // Future<ResponseModel> verifyToken(String email) async {
  //   _isLoading = true;
  //   update();
  //   Response response =
  //       await userStatusRepo.verifyToken(email, _verificationCode);
  //   ResponseModel responseModel;
  //   if (response.statusCode == 200) {
  //     responseModel = ResponseModel(true, response.body["message"]);
  //   } else {
  //     responseModel = ResponseModel(false, response.statusText);
  //   }
  //   _isLoading = false;
  //   update();
  //   return responseModel;
  // }

  // String _verificationCode = '';

  // String get verificationCode => _verificationCode;

  // void updateVerificationCode(String query) {
  //   _verificationCode = query;
  //   update();
  // }

  // String getUserToken() {
  //   return userStatusRepo.getUserToken();
  // }

  bool isMobileNumberValid() {
    if (mobileNumber.value.length != 11) {
      mobileNumberValidationError.value = 'mobile_number_error_msg'.tr;
      shouldShowError.value = true;
      return false;
    }
    mobileNumberValidationError.value = "";
    shouldShowError.value = false;
    return true;
  }

  // void toggleAgreeToTerms() {
  //   agreedToTerms = agreedToTerms ? false : true;
  //   update();
  // }

  // void agreeToTerms(bool value) {
  //   agreedToTerms = value;
  //   update();
  // }

  // Future<void> saveUserMobileNumber() async {
  //   await userStatusRepo.saveUserMobileNumber(mobileNumber.value);
  // }
}

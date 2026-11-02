import 'package:agentapp/services/telemetry.dart';
import 'dart:convert';

import 'package:agentapp/controller/sign_in_controller.dart';
import 'package:agentapp/data/model/response/check_user.dart';
import 'package:agentapp/data/model/response/response_model.dart';
import 'package:agentapp/data/repository/user_status_repo.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UserStatusController extends GetxController implements GetxService {
  final UserStatusRepo userStatusRepo;

  UserStatusController({required this.userStatusRepo});

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  var mobileNumber = "".obs;
  var mobileNumberValidationError = "".obs;
  var shouldShowError = false.obs;

  var otp = "".obs;

  var mno = "";

  String? otpReferenceId = "";

  bool? agreedToTerms = false;
  bool? shouldGoToRegistration;
  TextEditingController? mobileNumberController;

  CheckUser? checkUser;

  Future<CheckUser?> checkUserStatus() async {
    _isLoading = true;
    update();
    Response response = await userStatusRepo.checkUserStatus(
      mobileNumber.value,
    );
    if (response.statusCode == 200 && response.body != null) {
      checkUser = CheckUser.fromJson(response.body);
    }
    if (response.statusCode != 200 &&
        response.statusCode != 401 &&
        response.statusCode != 406 &&
        response.statusCode != 409) {
      showSnackBar(
        message: getResponseMessage(response),
        type: SnackbarType.Failed.index,
        position: SnackPosition.TOP,
      );
    }
    _isLoading = false;
    update();
    return checkUser;
  }

  Future<ResponseModel> generateOtp() async {
    _isLoading = true;
    update();
    Response response = await userStatusRepo.generateOtp(
      AppConstants.getDeviceTypeString(),
      mobileNumber.value,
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

  Future<ResponseModel> deviceValidateOtp() async {
    _isLoading = true;
    update();

    Response response = await userStatusRepo.deviceValidateOtp(
      otp.value,
      otpReferenceId,
      mobileNumber.value,
      "Login",
    );

    ResponseModel responseModel;
    if (response.statusCode == 200) {
      userStatusRepo.saveUserToken(response.body["jwt"]);
      Telemetry.login();

      Get.find<SignInController>().saveUserName(
        response.body["userLoginInfo"]["userName"],
      );
      Get.find<SignInController>().saveUserMobileNumber(mobileNumber.value);

      responseModel = ResponseModel(true, response.body["message"] ?? "");
    } else if (response.statusCode == 410) {
      // showCustomSnackBar(response?.body["message"]);
      responseModel = ResponseModel(false, response.body["message"]);
      Get.offAllNamed(RouteHelper.getPinInputRoute());
    } else if (response.statusCode == 400) {
      if (response.body is String) {
        responseModel = ResponseModel(
          false,
          jsonDecode(response.body)["message"],
        );
      } else {
        responseModel = ResponseModel(false, response.body['message']);
      }
    } else {
      responseModel = ResponseModel(false, response.body["message"]);
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  // Future<ResponseModel> validateOtp() async {
  //   _isLoading = true;
  //   update();

  //   Response response = await userStatusRepo.validateOtp(
  //     pin.value,
  //     otpReferenceId,
  //     mobileNumber.value,
  //   );

  //   ResponseModel responseModel;
  //   if (response.statusCode == 200) {
  //     responseModel = ResponseModel(true, response?.body["message"] ?? "");
  //   } else {
  //     responseModel = ResponseModel(false, response?.statusText) ?? "Failed!";
  //   }
  //   _isLoading = false;
  //   update();
  //   return responseModel;
  // }

  Future<void> updateToken() async {
    await userStatusRepo.updateToken();
  }

  Future<ResponseModel> verifyToken(String email) async {
    _isLoading = true;
    update();
    Response response = await userStatusRepo.verifyToken(
      email,
      _verificationCode,
    );
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      responseModel = ResponseModel(
        true,
        response.body["message"] ?? "Successful",
      );
    } else {
      responseModel = ResponseModel(false, response.statusText ?? "Failed!");
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  String _verificationCode = '';

  String get verificationCode => _verificationCode;

  void updateVerificationCode(String query) {
    _verificationCode = query;
    update();
  }

  String getUserToken() {
    return userStatusRepo.getUserToken();
  }

  bool isMobileNumberValid() {
    //String pattern = r'^(?:\+?88)?01[13-9]\d{8}$';
    //r'(^(?:[+0]88)?[0-9]{11}$)';
    // r'\+?(88)?0?1[3456789][0-9]{8}\b';
    RegExp regExp = RegExp(
      r'(^(01){1}[3456789]{1}(\d){8})$',
    ); //new RegExp(pattern);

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
    agreedToTerms = agreedToTerms! ? false : true;
    update();
  }

  void agreeToTerms(bool? value) {
    agreedToTerms = value;
    update();
  }

  Future<void> saveUserMobileNumber() async {
    await userStatusRepo.saveUserMobileNumber(mobileNumber.value);
  }

  Future<void> saveUserMno() async {
    await userStatusRepo.saveUserMno(mno);
  }

  bool shouldRegisterUser(String userStatus, String verificationStatus) {
    return userStatus == AppConstants.USER_STATUS_NOT_FOUND;
  }

  void logout() async {
    _isLoading = true;
    if (getUserToken() != '' || getUserToken().isNotEmpty) {
      await userStatusRepo.logoutUser();
      await Get.find<SignInController>().clearSharedData();
    }
    _isLoading = false;
    if (Get.currentRoute !=
        RouteHelper.getSignInRoute(userStatusRepo.getUserMobile())) {
      Get.offAllNamed(
        RouteHelper.getSignInRoute(userStatusRepo.getUserMobile()),
      );
    }
  }

  String getUserName() {
    return userStatusRepo.getUserName();
  }

  String getUserMobile() {
    return userStatusRepo.getUserMobile();
  }
}

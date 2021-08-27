import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/data/model/response/response_model.dart';
import 'package:mfs_agent/data/repository/sign_in_repo.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PinChangeController extends GetxController implements GetxService {
  final SignInRepo signInRepo;
  final SharedPreferences sharedPreferences;

  PinChangeController({
    @required this.signInRepo,
    @required this.sharedPreferences,
  });

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  var mobileNumber = "";
  var errorMessage = "".obs;
  var pin = "".obs;
  var shouldShowError = false.obs;

  var obscurePin = true.obs;

  Future<ResponseModel> login(String phoneNumber, String pin) async {
    _isLoading = true;
    update();
    Response response = await signInRepo.login(phoneNumber, pin);
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      signInRepo.saveUserToken(response.body["jwt"]);
      saveUserMobileNumber(phoneNumber);
      responseModel = ResponseModel(true, 'successful');
    } else {
      responseModel = ResponseModel(false, response.body["message"]);
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  String getUserMobileNumber() {
    return sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);
  }

  Future<void> saveUserMobileNumber(String phoneNumber) async {
    String newPhoneNumber;
    if (phoneNumber == null || phoneNumber.isEmpty)
      newPhoneNumber = mobileNumber;
    else
      newPhoneNumber = phoneNumber;
    return await sharedPreferences.setString(
        AppConstants.USER_MOBILE_NUMBER, newPhoneNumber);
  }

  bool isInputsValid(String pin) {
    String pattern = r'\+?(88)?0?1[56789][0-9]{8}\b';
    RegExp regExp = new RegExp(pattern);

    if (mobileNumber == null) {
      errorMessage.value = 'mobile_number_error_msg'.tr;
      shouldShowError.value = true;
      return false;
    } else if (mobileNumber.length != 11 || !regExp.hasMatch(mobileNumber)) {
      errorMessage.value = 'mobile_number_error_msg'.tr;
      shouldShowError.value = true;
      return false;
    } else if (pin == null || pin.length != 4) {
      errorMessage.value = 'pin_error_msg'.tr;
      return false;
    }
    errorMessage.value = "";
    shouldShowError.value = false;
    return true;
  }

  bool isLoggedIn() {
    return signInRepo.isLoggedIn();
  }

  String getUserToken() {
    return signInRepo.getUserToken();
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/data/model/response/response_model.dart';
import 'package:mfs_agent/data/repository/auth_repo.dart';
import 'package:mfs_agent/data/repository/sign_in_repo.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignInController extends GetxController implements GetxService {
  final SignInRepo signinRepo;
  final AuthRepo authRepo;
  final SharedPreferences sharedPreferences;

  SignInController(
      {@required this.signinRepo,
      @required this.authRepo,
      @required this.sharedPreferences});

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  var mobileNumber = "".obs;
  var mobileNumberValidationError = "".obs;
  var shouldShowError = false.obs;

  @override
  void onInit() {
    getUserMobileNumber();
    super.onInit();
  }

  Future<ResponseModel> login(String phoneNUmber, String pin) async {
    _isLoading = true;
    update();
    Response response = await signinRepo.login(phoneNUmber, pin);
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      responseModel = ResponseModel(true, 'successful');
    } else {
      responseModel = ResponseModel(false, response.body["message"]);
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  void getUserMobileNumber() {
    mobileNumber =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER).obs;
  }

  bool isMobileNumberValid() {
    if (mobileNumber.value == null) {
      mobileNumberValidationError.value = 'mobile_number_error_msg'.tr;
      shouldShowError.value = true;
      return false;
    } else if (mobileNumber.value.length != 11) {
      mobileNumberValidationError.value = 'mobile_number_error_msg'.tr;
      shouldShowError.value = true;
      return false;
    }
    mobileNumberValidationError.value = "";
    shouldShowError.value = false;
    return true;
  }
}

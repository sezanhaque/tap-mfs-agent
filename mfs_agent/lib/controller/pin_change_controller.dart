import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/data/model/response/response_model.dart';
import 'package:mfs_agent/data/repository/menu_repo.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PinChangeController extends GetxController implements GetxService {
  final SharedPreferences sharedPreferences;
  final MenuRepo menuRepo;

  PinChangeController({
    @required this.sharedPreferences,
    @required this.menuRepo,
  });

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  var currentPinValid = false.obs;
  var newPinValid = false.obs;
  var confirmPinValid = false.obs;

  var currentPinErrMsg = "".obs;
  var newPinErrMsg = "".obs;
  var confirmPinErrMsg = "".obs;

  String confirmNewPin;
  String currentPin;
  String newPin;

  Future<ResponseModel> pinUpdate() async {
    _isLoading = true;
    update();
    Response response = await menuRepo.pinUpdate(currentPin, newPin);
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

  bool isInputsValid(String pin, RxString errorMsg) {
    // String pattern = r'\+?(88)?0?1[56789][0-9]{8}\b';
    // RegExp regExp = new RegExp(pattern);

    if (pin == null || pin.trim() == '' || pin.length != 4) {
      errorMsg.value = "enter_a_valid_pin".tr;

      return false;
    } else {
      errorMsg.value = '';
      return true;
    }
  }

  // bool isLoggedIn() {
  //   return signInRepo.isLoggedIn();
  // }

  // String getUserToken() {
  //   return signInRepo.getUserToken();
  // }
}

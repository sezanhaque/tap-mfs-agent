import 'package:agentapp/services/telemetry.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:dio/dio.dart' show DioException;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/model/response/response_model.dart';
import '../data/model/response/user_presence_response.dart';
import '../data/repository/sign_in_repo.dart';
import '../helper/colors_utils.dart';
import '../helper/route_helper.dart';
import '../helper/ui_utils.dart';
import '../services/sim_state_service.dart';
import '../util/app_constants.dart';
import '../util/dimensions.dart';
import '../view/commonComponents/custom_dialog.dart';
import '../view/commonComponents/custom_snackbar.dart';
import 'user_status_controller.dart';

class SignInController extends GetxController implements GetxService {
  final SignInRepo signInRepo;
  final SharedPreferences sharedPreferences;

  SignInController({required this.signInRepo, required this.sharedPreferences});

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  String? mobileNumber = "";
  var errorMessage = "".obs;
  var pin = "".obs;
  var shouldShowError = false.obs;

  var obscurePin = true.obs;

  Future<ResponseModel> checkUserStatus() async {
    _isLoading = true;
    update();
    late ResponseModel responseModel;
    try {
      final UserPresenceResponse presence = await signInRepo.checkUserStatus(
        mobileNumber!,
      );

      if (shouldAllowLogin(presence.userStatus, presence.verificationStatus)) {
        responseModel = ResponseModel(true, presence.message ?? 'Successful');
      } else {
        responseModel = ResponseModel(
          false,
          presence.message ?? 'No Agent Found!',
        );
      }
    } on DioException catch (e) {
      // 406/409 are handled globally by ApiCheckerInterceptor (session cleared +
      // snackbar), so they must not raise a second snackbar here.
      final int? statusCode = e.response?.statusCode;
      responseModel = ResponseModel(
        false,
        _errorMessage(e),
        statusCode: statusCode ?? 0,
      );
      if (statusCode != 406 && statusCode != 409) {
        showSnackBar(
          message: responseModel.message,
          type: SnackbarType.Failed.index,
          position: SnackPosition.TOP,
        );
      }
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  /// Server message when there is one, otherwise the transport error text.
  String _errorMessage(DioException e) {
    final dynamic body = e.response?.data;
    if (body is Map && body['message'] is String) return body['message'];
    return e.response?.statusMessage ?? e.message ?? 'Failed!';
  }

  Future<ResponseModel?> login() async {
    _isLoading = true;
    update();
    Response response = await signInRepo.login(mobileNumber, pin.value);
    ResponseModel? responseModel;
    try {
      if (response.statusCode == 200) {
        signInRepo.saveUserToken(response.body["jwt"]);
        saveUserName(response.body["userLoginInfo"]["userName"]);
        saveUserMobileNumber(mobileNumber);
        Telemetry.login();
        responseModel = ResponseModel(
          true,
          response.body["message"] ?? 'Successful',
        );
      } else if (response.statusCode != 406 && response.statusCode != 409) {
        responseModel = ResponseModel(
          false,
          response.body["message"] ?? 'Failed',
          statusCode: response.statusCode!,
        );
        showSnackBar(
          message: responseModel.message,
          type: SnackbarType.Failed.index,
          position: SnackPosition.TOP,
        );
      } else {
        responseModel = ResponseModel(
          false,
          response.body["message"] ?? 'Failed',
        );
      }
    } catch (e) {
      showSnackBar(
        message: getResponseMessage(response),
        type: SnackbarType.Failed.index,
        position: SnackPosition.TOP,
      );
    } finally {
      _isLoading = false;
      update();
    }
    return responseModel;
  }

  String? getUserMobileNumber() {
    return sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);
  }

  Future<bool> saveUserMobileNumber(String? phoneNumber) async {
    String? newPhoneNumber;
    if (phoneNumber == null || phoneNumber.isEmpty) {
      newPhoneNumber = mobileNumber;
    } else {
      newPhoneNumber = phoneNumber;
    }
    return await sharedPreferences.setString(
      AppConstants.USER_MOBILE_NUMBER,
      newPhoneNumber!,
    );
  }

  Future<bool> saveUserName(String userName) async {
    return await sharedPreferences.setString(
      AppConstants.AGENT_USER_NAME,
      userName,
    );
  }

  bool isInputsValid() {
    String pattern = r'^(?:\+?88)?01[13-9]\d{8}$';
    // r'\+?(88)?0?1[3456789][0-9]{8}\b';
    RegExp regExp = RegExp(pattern);

    if (mobileNumber == null) {
      errorMessage.value = 'mobile_number_error_msg'.tr;
      shouldShowError.value = true;
      return false;
    } else if ( //mobileNumber.length != 11 ||
    !regExp.hasMatch(mobileNumber!)) {
      errorMessage.value = 'mobile_number_error_msg'.tr;
      shouldShowError.value = true;
      return false;
    } else if (pin.value.length != 4) {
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

  bool shouldAllowLogin(String? userStatus, String? verificationStatus) {
    return userStatus ==
        AppConstants
            .USER_STATUS_PRESENT /* &&
        (verificationStatus == null || verificationStatus == "null")*/;
  }

  Future<bool> clearSharedData() async {
    return await signInRepo.clearSharedData();
  }

  /// UnBind user from device.
  ///
  /// Clear shared preferences and navigate to user mobile number input page.
  ///
  /// Show error dialog message if sim card is not present.
  ///
  /// If sim card is present, navigate to user mobile number input page.
  void unBindUser() {
    sharedPreferences.remove(AppConstants.USER_MOBILE_NUMBER);
    sharedPreferences.remove(AppConstants.TOKEN);

    if (Get.currentRoute != RouteHelper.getUserMobileNumberInputRoute()) {
      Get.offAllNamed(RouteHelper.getUserMobileNumberInputRoute());
    }

    Future.delayed(Duration(seconds: 1), () {
      showErrorDialogMessage(
        message: "sim_not_present".tr,
        buttonText: "try_again",
        isDismissible: false,
        canPop: false,
        footerWidgetOnTap: () async {
          bool isSimPresent = await checkSimStatus();

          if (isSimPresent) {
            Get.back();
          }
        },
      );
    });
  }

  /// Check if sim card is present or not.
  ///
  /// Returns true if sim card is present, false otherwise.
  Future<bool> checkSimStatus() async {
    Map<String, dynamic> simStates = await SimStateService.getSimStates();
    return simStates["hasSim"] ?? false;

    // return await SmsConsentService.isSimPresent();
  }

  /// Show error dialog message
  void showErrorDialogMessage({
    String? message,
    bool isError = true,
    bool isDismissible = true,
    bool canPop = true,
    String buttonText = 'back',
    Function? footerWidgetOnTap,
    Function? onClose,
  }) {
    showMessageDialog(
      canPop: canPop,
      isError: isError,
      isDismissible: isDismissible,
      onClose:
          onClose ??
          () {
            Get.back();
          },
      bodyContent: Text(
        message ?? 'something_went_wrong'.tr,
        textAlign: TextAlign.center,
      ),
      footerContent: Text(
        buttonText.tr,
        style: TextStyle(
          fontSize: Dimensions.FONT_SIZE_LARGE,
          color: BtnTextColor,
        ),
      ),
      footerBgColor: ErrorColor,
      footerWidgetOnTap:
          footerWidgetOnTap ??
          () {
            Get.back();
          },
    );
  }

  // Check device info
  Future<Response> checkDeviceInfo() async {
    _isLoading = true;
    update();

    Response response = await signInRepo.checkDeviceInfo(
      mobileNumber,
      pin.value,
    );

    if (response.statusCode == 200) {
      var otpReferenceId = response.body["otpReferenceId"];

      if (otpReferenceId != null && otpReferenceId != "") {
        Get.find<UserStatusController>().otpReferenceId = otpReferenceId;
      }
    }

    _isLoading = false;
    update();
    return response;
  }
}

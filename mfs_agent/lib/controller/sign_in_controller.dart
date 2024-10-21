import 'package:agentapp/controller/user_status_controller.dart';
import 'package:agentapp/data/model/response/response_model.dart';
import 'package:agentapp/data/repository/sign_in_repo.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignInController extends GetxController implements GetxService {
  final SignInRepo signInRepo;
  final SharedPreferences sharedPreferences;

  SignInController({
    required this.signInRepo,
    required this.sharedPreferences,
  });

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
    Response response = await signInRepo.checkUserStatus(mobileNumber!);
    late ResponseModel responseModel;
    if (response.statusCode == 200) {
      String? userStatus = response.body["userStatus"];
      String? verificationStatus = response.body["verificationStatus"];

      if (shouldAllowLogin(userStatus, verificationStatus))
        responseModel =
            ResponseModel(true, response.body["message"] ?? 'Successful');
      else
        responseModel =
            ResponseModel(false, response.body["message"] ?? 'No Agent Found!');
    } else if (response.statusCode != 406 && response.statusCode != 409) {
      responseModel = ResponseModel(false, response.statusText ?? "Failed!");

      showSnackBar(
          message: responseModel.message,
          type: SnackbarType.Failed.index,
          position: SnackPosition.TOP);
    } else {
      responseModel = ResponseModel(false, response.statusText ?? "Failed!");
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  Future<ResponseModel> login() async {
    _isLoading = true;
    update();
    Response response = await signInRepo.login(mobileNumber, pin.value);
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      signInRepo.saveUserToken(response.body["jwt"]);
      saveUserName(response.body["userLoginInfo"]["userName"]);
      saveUserMobileNumber(mobileNumber);
      responseModel =
          ResponseModel(true, response.body["message"] ?? 'Successful');
    } else if (response.statusCode != 406 && response.statusCode != 409) {
      responseModel = ResponseModel(false, response.body["message"] ?? 'Failed',
          statusCode: response.statusCode!);
      showSnackBar(
          message: responseModel.message,
          type: SnackbarType.Failed.index,
          position: SnackPosition.TOP);
    } else {
      responseModel =
          ResponseModel(false, response.body["message"] ?? 'Failed');
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  String? getUserMobileNumber() {
    return sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);
  }

  Future<bool> saveUserMobileNumber(String? phoneNumber) async {
    String? newPhoneNumber;
    if (phoneNumber == null || phoneNumber.isEmpty)
      newPhoneNumber = mobileNumber;
    else
      newPhoneNumber = phoneNumber;
    return await sharedPreferences.setString(
        AppConstants.USER_MOBILE_NUMBER, newPhoneNumber!);
  }

  Future<bool> saveUserName(String userName) async {
    return await sharedPreferences.setString(
        AppConstants.AGENT_USER_NAME, userName);
  }

  bool isInputsValid() {
    String pattern = r'^(?:\+?88)?01[13-9]\d{8}$';
    // r'\+?(88)?0?1[3456789][0-9]{8}\b';
    RegExp regExp = new RegExp(pattern);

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
        (verificationStatus == null || verificationStatus == "null")*/
        ;
  }

  Future<bool> clearSharedData() async {
    return await signInRepo.clearSharedData();
  }

  void unBindUser() {
    // sharedPreferences.clear();
    sharedPreferences.remove(AppConstants.USER_MOBILE_NUMBER);
    sharedPreferences.remove(AppConstants.TOKEN);
    Get.offAllNamed(RouteHelper.getUserMobileNumberInputRoute());
  }

  // Check device info
  Future<Response> checkDeviceInfo() async {
    _isLoading = true;
    update();

    Response response =
        await signInRepo.checkDeviceInfo(mobileNumber, pin.value);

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

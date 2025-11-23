import 'dart:developer';

import 'package:agentapp/controller/user_status_controller.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiChecker {
  static void checkApi(Response response) {
    SharedPreferences sharedPreferences = Get.find<SharedPreferences>();
    if (response.statusCode == 401) {
      UserStatusController controller = Get.find<UserStatusController>();
      controller.logout();
      log("API Checker: Unauthorized! Logging out user.", name: "ApiChecker");
      showSnackBar(
        title: 'session_expired'.tr,
        message: 'session_expired_due_to_inactivity'.tr,
        type: SnackbarType.Warning.index,
        position: SnackPosition.TOP,
      );
    }
    if (response.statusCode == 406 || response.statusCode == 409) {
      sharedPreferences.remove(AppConstants.USER_MOBILE_NUMBER);
      sharedPreferences.remove(AppConstants.TOKEN);

      if (Get.currentRoute != RouteHelper.getUserMobileNumberInputRoute()) {
        Get.offAllNamed(RouteHelper.getUserMobileNumberInputRoute());
      }

      showSnackBar(
        message: getResponseMessage(response),
        type: SnackbarType.Failed.index,
        position: SnackPosition.TOP,
      );
    }
  }
}

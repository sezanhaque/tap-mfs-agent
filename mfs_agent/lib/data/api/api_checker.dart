import 'package:get/get.dart';
import 'package:mfs_agent/controller/auth_controller.dart';
import 'package:mfs_agent/controller/sign_in_controller.dart';
import 'package:mfs_agent/controller/splash_controller.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/view/commonComponents/custom_snackbar.dart';

class ApiChecker {
  static void checkApi(Response response) {
    if (response.statusCode == 401) {
      Get.find<SignInController>().clearSharedData();
      var mobileNumber = Get.find<SignInController>().getUserMobileNumber();
      Get.offAllNamed(RouteHelper.getSignInRoute(mobileNumber));
    } else {
      //showCustomSnackBar(response.statusText);
    }
  }
}

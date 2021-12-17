import 'package:agentapp/controller/sign_in_controller.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:get/get.dart';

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

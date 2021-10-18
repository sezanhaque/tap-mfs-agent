import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/user_status_controller.dart';
import 'package:mfs_agent/data/repository/menu_repo.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/util/dimensions.dart';
import 'package:mfs_agent/view/commonComponents/custom_dialog.dart';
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

  Future<void> pinUpdate(currentPin, newPin) async {
    _isLoading = true;
    update();

    showProcessingDialog(bodyText: 'confirming_new_pin'.tr);
    Response response = await menuRepo.pinUpdate(currentPin, newPin);
    if (response.statusCode == 200) {
      Get.back();
      showMessageDialog(
          isError: false,
          bodyContent: Text(
            'pin_change_success_message'.tr,
            textAlign: TextAlign.center,
          ),
          footerContent: Text(
            'sign_in'.tr,
            style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
          ),
          footerBgColor: PrimaryColor,
          footerWidgetOnTap: () => logout());
    } else if (response.statusCode == 400) {
      Get.back();
      showMessageDialog(
          isError: true,
          bodyContent:
              Text('pin_change_error_message'.tr, textAlign: TextAlign.center),
          footerContent: Text(
            'try_again'.tr,
            style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
          ),
          footerBgColor: ErrorColor,
          footerWidgetOnTap: () => Get.back());
    } else {
      Get.back();
      showMessageDialog(
          isError: true,
          bodyContent: Text(
            response?.statusText ?? "Failed!",
            textAlign: TextAlign.center,
          ),
          footerContent: Text(
            'try_again'.tr,
            style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
          ),
          footerBgColor: ErrorColor,
          footerWidgetOnTap: () => Get.back());
    }
    _isLoading = false;
    update();
  }

  void logout() {
    UserStatusController controller = Get.find<UserStatusController>();
    controller.logout();
  }
}

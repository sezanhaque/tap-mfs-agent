import 'package:agentapp/controller/insurance_controller.dart';
import 'package:agentapp/data/repository/utility_bill_repo.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/models/utility_bill_payload_model.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UtilityBillController extends GetxController {
  final UtilityBillRepo _utilityBillRepo;
  final SharedPreferences _sharedPreferences;

  UtilityBillController(
      {required UtilityBillRepo utilityBillRepo,
      required SharedPreferences sharedPreferences})
      : _utilityBillRepo = utilityBillRepo,
        _sharedPreferences = sharedPreferences;

  late UtilityBillPayloadModel utilityBillList;
  late UtilityBillPayloadModel filteredUtilityBillList;
  var isLoading = false.obs;

  TextEditingController searchTextController = TextEditingController(text: "");

  late UtilityBillPayloadModel selectedUtilityBill;

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onClose() {
    super.onClose();
  }

  /// Fetch utility bills with payload
  Future<void> fetchUtilityListWithPayload() async {
    try {
      isLoading(true);

      Response response = await _utilityBillRepo.fetchUtilityListWithPayload();

      if (response.statusCode == 200 && response.body != null) {
        print(response.body);
        utilityBillList = UtilityBillPayloadModel.fromJson(response.body);
        filteredUtilityBillList = utilityBillList;
      } else {
        print("Error fetching utility bills");
        showErrorDialogMessage(message: "error_fetching_bills".tr);
      }
    } catch (e) {
      print(e);
      showErrorDialogMessage();
    } finally {
      isLoading(false);
    }
  }

  /// Filter utility bills by search text
  void filterUtilityBillList() {
    String searchText = searchTextController.text.trim().toLowerCase();

    if (searchText.isEmpty) {
      filteredUtilityBillList = utilityBillList;
    } else {
      utilityBillList.data.forEach((element) {
        if (element.billerName.toLowerCase().contains(searchText) ||
            element.billerCode.toLowerCase().contains(searchText)) {
          filteredUtilityBillList.data.add(element);
        }
      });
    }
  }
}

/// Show error dialog message
void showErrorDialogMessage(
    {String? message,
    bool isError = true,
    Function? footerWidgetOnTap,
    Function? onClose}) {
  showMessageDialog(
      isError: isError,
      isDismissible: true,
      onClose: onClose ??
          () {
            Get.back();
            Get.back();
          },
      bodyContent: Text(message ?? 'something_went_wrong'.tr,
          textAlign: TextAlign.center),
      footerContent: Text(
        'back'.tr,
        style: TextStyle(
            fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
      ),
      footerBgColor: ErrorColor,
      footerWidgetOnTap: footerWidgetOnTap ??
          () {
            Get.back();
            Get.back();
          });
}

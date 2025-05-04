import 'dart:developer';

import 'package:agentapp/data/repository/token_history_repo.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/models/tokens/token_item_model.dart';
import 'package:agentapp/models/tokens/token_service_list_model.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TokenHistoryController extends GetxController {
  final TokenHistoryRepo tokenHistoryRepo;
  final SharedPreferences sharedPreferences;

  TokenHistoryController(
      {required this.tokenHistoryRepo, required this.sharedPreferences});

  RxBool isLoading = false.obs;
  RxList<TokenServiceListModel> tokenServiceList =
      <TokenServiceListModel>[].obs;

  RxList<TokenItemModel> tokenItemList = <TokenItemModel>[].obs;
  TokenItemModel selectedTokenItem = TokenItemModel();

  Future<void> fetchTokens() async {
    isLoading.value = true;
    try {
      final Response response = await tokenHistoryRepo.fetchTokens();
      if (response.statusCode == 200 &&
          response.body != null &&
          response.body is List) {
        tokenServiceList.value = (response.body as List)
            .map((item) => TokenServiceListModel.fromMap(item))
            .toList()
            .cast<TokenServiceListModel>();

        tokenItemList.value = tokenServiceList
            .expand((service) => service.itemList ?? [])
            .toList()
            .cast<TokenItemModel>();
      } else {
        log("Error fetching tokens: ${response.statusCode}");

        showErrorDialogMessage(message: "error_fetching_tokens".tr);
      }
    } catch (e) {
      log("Exception: $e");
      showErrorDialogMessage(message: "something_went_wrong".tr);
    } finally {
      isLoading.value = false;
    }
  }

  void showErrorDialogMessage(
      {String? message,
      bool isError = true,
      Function? footerWidgetOnTap,
      Function? onClose,
      bool isDismissible = true}) {
    showMessageDialog(
        isError: isError,
        isDismissible: isDismissible,
        onClose: onClose ??
            () {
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
            });
  }
}

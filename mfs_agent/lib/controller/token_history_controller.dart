import 'package:agentapp/data/repository/token_history_repo.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/models/tokens/token_model/token_model.dart';
import 'package:agentapp/models/tokens/token_model/token_recharge_model.dart';
import 'package:agentapp/models/tokens/token_service/token_item_model.dart';
import 'package:agentapp/models/tokens/token_service/token_service_list_model.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TokenHistoryController extends GetxController {
  final TokenHistoryRepo tokenHistoryRepo;

  TokenHistoryController({required this.tokenHistoryRepo});

  RxBool isLoading = false.obs;
  RxList<TokenServiceListModel> tokenServiceList =
      <TokenServiceListModel>[].obs;

  RxList<TokenItemModel> tokenItemList = <TokenItemModel>[].obs;
  TokenItemModel selectedTokenItem = TokenItemModel();

  RxList<TokenRechargeModel> tokenRechargeList = <TokenRechargeModel>[].obs;

  /// Fetches the token service list from the API.
  Future<void> fetchTokenServiceList() async {
    isLoading.value = true;

    try {
      final Response response = await tokenHistoryRepo.fetchTokenServiceList();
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
        print("Error fetching tokens: ${response.statusCode}");

        showErrorDialogMessage(message: "error_fetching_tokens".tr);
      }
    } catch (e) {
      print("Exception: $e");
      showErrorDialogMessage(message: "something_went_wrong".tr);
    } finally {
      isLoading.value = false;
    }
  }

  /// On tap of next button in the service screen, navigate to the input screen.
  void onServiceScreenNextTap(TokenItemModel tokenItem) {
    FocusManager.instance.primaryFocus?.unfocus();
    selectedTokenItem = tokenItem;
    Get.toNamed(RouteHelper.getTokenInputScreenRoute());
  }

  /// On tap of next button in the input screen, fetch the tokens for the given meter number and service code.
  Future<void> onInputScreenNextTap({
    required String meterNumber,
    required String serviceCode,
  }) async {
    FocusManager.instance.primaryFocus?.unfocus();
    isLoading.value = true;

    try {
      final Response response = await tokenHistoryRepo.fetchPrepaidTokens(
        meterNumber: meterNumber,
        serviceCode: serviceCode,
      );

      if (response.statusCode == 200 && response.body != null) {
        TokenModel tokenModel = TokenModel.fromJson(response.body);

        if (tokenModel.responseCode == "100" ||
            tokenModel.responseCode == "500") {
          showErrorDialogMessage(
            message: tokenModel.responseMessage ?? "data_not_found".tr,
          );
        } else if (tokenModel.responseCode == "200" &&
            tokenModel.data?.recharges != null &&
            tokenModel.data!.recharges!.isNotEmpty) {
          tokenRechargeList.value = tokenModel.data!.recharges!;

          Get.toNamed(RouteHelper.getTokenListScreenRoute());
        }
      } else {
        print("Error fetching tokens: ${response.body}");

        showErrorDialogMessage(message: "error_fetching_tokens".tr);
      }
    } catch (e) {
      print("Exception: $e");

      showErrorDialogMessage(message: "something_went_wrong".tr);
    } finally {
      isLoading.value = false;
    }
  }

  void showErrorDialogMessage({
    String? message,
    bool isError = true,
    Function? footerWidgetOnTap,
    Function? onClose,
    bool isDismissible = true,
  }) {
    showMessageDialog(
      isError: isError,
      isDismissible: isDismissible,
      onClose: onClose ?? () => Get.back(),
      bodyContent: Text(
        message ?? 'something_went_wrong'.tr,
        textAlign: TextAlign.center,
      ),
      footerContent: Text(
        'back'.tr,
        style: TextStyle(
          fontSize: Dimensions.FONT_SIZE_LARGE,
          color: BtnTextColor,
        ),
      ),
      footerBgColor: ErrorColor,
      footerWidgetOnTap: footerWidgetOnTap ?? () => Get.back(),
    );
  }
}

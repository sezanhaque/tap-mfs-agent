import 'package:agentapp/data/repository/receipt_details_repo.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/models/receipt_details/receipt_details_response_data_model.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:dio/dio.dart' show DioException;
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReceiptDetailsController extends GetxController {
  final ReceiptDetailsRepo receiptDetailsRepo;
  final SharedPreferences sharedPreferences;

  ReceiptDetailsController({
    required this.receiptDetailsRepo,
    required this.sharedPreferences,
  });

  // Get the instance of the controller from anywhere in the app.
  static ReceiptDetailsController get instance => Get.find();

  var isLoading = false.obs;
  ReceiptDetailsResponseDataModel? receiptDetailsResponseDataModel;

  /// Get Receipt Data.
  Future<void> getReceiptData({
    required String transactionId,
    required String transactionType,
  }) async {
    try {
      isLoading(true);
      receiptDetailsResponseDataModel = await receiptDetailsRepo.getReceiptData(
        transactionId: transactionId,
        transactionType: transactionType,
      );

      if (receiptDetailsResponseDataModel?.responseType == "ERROR" ||
          receiptDetailsResponseDataModel?.responseCode == "501" ||
          receiptDetailsResponseDataModel?.responseCode == "101") {
        showErrorDialogMessage(
          message: receiptDetailsResponseDataModel?.responseMessage ??
              "data_not_found".tr,
          isDismissible: false,
        );
      }
    } on DioException catch (e) {
      // Non-2xx now arrives as an exception; keep surfacing the server message.
      final dynamic body = e.response?.data;
      showErrorDialogMessage(
        message: getResponseMessage(
          Response<dynamic>(
            statusCode: e.response?.statusCode,
            body: body is Map ? body : null,
            statusText: e.response?.statusMessage,
          ),
        ),
        isDismissible: false,
      );
    } catch (e) {
      showErrorDialogMessage(isDismissible: false);
    } finally {
      isLoading(false);
    }
  }

  /// Show error dialog message
  void showErrorDialogMessage({
    String? message,
    bool isError = true,
    bool isDismissible = true,
    Function? footerWidgetOnTap,
    Function? onClose,
  }) {
    showMessageDialog(
      isError: isError,
      isDismissible: isDismissible,
      onClose:
          onClose ??
          () {
            Get.back();
            Get.back();
          },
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
      footerWidgetOnTap:
          footerWidgetOnTap ??
          () {
            Get.back();
            Get.back();
          },
    );
  }
}

import 'dart:async';

import 'package:agentapp/data/repository/statement_repo.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/statement_model.dart';
import 'package:agentapp/services/receipt_service.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/card.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:agentapp/view/screens/home/receipt_config_data_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

class StatementController extends GetxController implements GetxService {
  StatementController({required this.statementRepo});

  final StatementRepo statementRepo;
  String ErrorMessage = "";
  List<StatementModel> statements = [];
  List<ReceiptConfigDataModel> receiptConfigList = [];
  List<String> serviceCodesForDropdown = [];
  String serviceCode = "";
  String statementTrxId = "";

  final GlobalKey<FormBuilderState> statementFormKey =
      GlobalKey<FormBuilderState>();
  final FocusNode statementTrxIdFocusNode = FocusNode();
  final TextEditingController statementTrxIdController =
      TextEditingController();

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  set isLoading(bool val) => _isLoading = val != _isLoading ? val : _isLoading;

  Future<void> getStatement() async {
    isLoading = true;

    Response response = await statementRepo.getStatementData();

    if (response.statusCode == 200) {
      statements = List<StatementModel>.from(
        response.body['statement'].map(
          ((item) => StatementModel.fromJson(item)),
        ),
      );

      // addTempStatement();

      // Get Receipt Config Data Model
      Response receiptResponse = await statementRepo.getReceiptConfigData();
      if (receiptResponse.statusCode == 200) {
        receiptConfigList.clear();
        serviceCodesForDropdown.clear();

        receiptConfigList = List<ReceiptConfigDataModel>.from(
          receiptResponse.body.map(
            ((item) => ReceiptConfigDataModel.fromJson(item)),
          ),
        );

        for (var element in receiptConfigList) {
          serviceCodesForDropdown.add(element.code!);
        }
        addServiceCodes();
      }
    }
    isLoading = false;
    update();
  }

  bool isSameDate(DateTime other) {
    var currentDate = DateTime.now();
    return currentDate.year == other.year &&
        currentDate.month == other.month &&
        currentDate.day == other.day;
  }

  void downloadManualStatement(String transactionType, String trxCode) {
    if (ReceiptService.isServiceValueImplemented(transactionType)) {
      Get.toNamed(
        RouteHelper.getReceiptDetailsRoute(),
        arguments: [
          {"transactionId": trxCode},
          {"transactionType": transactionType},
        ],
      );
    }
  }

  /// Add dynamic receipt service codes to dropdown list
  void addServiceCodes() {
    // 2. Collect all items into a temporary list
    List<String> rawList = [];

    for (var element in ReceiptService.servicesList) {
      element.forEach((key, value) {
        rawList.add(value);
      });
    }

    // 3. Remove duplicates using .toSet() and re-assign
    serviceCodesForDropdown = rawList.toSet().toList();

    // 4. Sort the unique list
    serviceCodesForDropdown.sort((a, b) => a.compareTo(b));

    update();
  }

  /// Add a temporary statement for testing purpose
  void addTempStatement() {
    StatementModel tempStatement = StatementModel.fromJson({
      "transactionType": "DESPR",
      "amount": 1000.00,
      "transactionDate": "2024-03-15T12:00:00.000Z",
      "txCode": "xxxxx",
      "senderNumber": 01711111111,
      "receiverNumber": 01711111111,
      "senderName": "Sender Name",
      "receiverName": "Receiver Name",
      "actionType": "DEBIT",
    });

    statements.insert(0, tempStatement);
  }


  /// Get the implemented receipt config data
  Future<Response> getReceiptConfigData() async {
    return statementRepo.getReceiptConfigData();
  }

  void getProcessingDialog({String message = ""}) {
    message = message.isEmpty ? "processing".tr : message;

    Get.dialog(
      PopScope(
        onPopInvokedWithResult: (didPop, result) => () async {
          if (didPop) {
            return;
          }
        },
        child: AppDialog(
          isDismissible: false,
          child: Center(
            child: (Column(
              children: [
                Container(
                  height: 83,
                  width: 83,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    // shape: BoxShape.circle,
                    borderRadius: BorderRadius.all(Radius.circular(100)),
                    border: Border.all(width: 4, color: PrimaryColor),
                  ),
                  child: Center(child: CircularProgressIndicator()),
                ),
                SpaceVerticalMedium(),
                Text(message.tr),
                SpaceVerticalMedium(),
              ],
            )),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  void getErrorDialog(StatementController controller, String errorText) {
    Get.dialog(
      PopScope(
        onPopInvokedWithResult: (didPop, result) => () async {
          if (didPop) {
            Get.back();
            controller.update();
            return;
          }
        },
        child: AppDialog(
          isDismissible: false,
          padding: EdgeInsets.only(top: 10),
          child: Container(
            constraints: BoxConstraints(
              minHeight: 100,
              minWidth: double.infinity,
            ),
            child: Column(
              children: [
                SvgPicture.asset(
                  ImageConstants.TRNS_ALERT,
                  height: 125,
                  fit: BoxFit.fitHeight,
                ),
                SpaceVerticalMedium(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(errorText, textAlign: TextAlign.center),
                ),
                SpaceVerticalMedium(),
                GestureDetector(
                  onTap: () {
                    Get.back();
                    resetThisPage();
                    // controller.update();
                  },
                  child: CardWrap(
                    cardWidth: double.maxFinite,
                    cardHeight: 51,
                    color: ErrorColor,
                    child: Center(
                      child: Text(
                        "please_try_again".tr,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: Dimensions.FONT_SIZE_LARGE,
                          color: BtnTextColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  void resetThisPage() {
    isLoading = false;
    ErrorMessage = '';
    serviceCode = "";
    statementTrxId = "";
    receiptConfigList.clear();
    serviceCodesForDropdown.clear();
    statementTrxIdController.text = "";
    statementTrxIdFocusNode.unfocus();
  }
}

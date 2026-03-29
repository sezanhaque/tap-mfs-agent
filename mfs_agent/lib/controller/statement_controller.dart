import 'dart:async';

import 'package:agentapp/data/model/response/bpdb_prepaid_receipt_model.dart';
import 'package:agentapp/data/model/response/dpdc_postpaid_receipt_model.dart';
import 'package:agentapp/data/model/response/dpdc_prepaid_receipt_model.dart';
import 'package:agentapp/data/model/response/reb_postpaid_receipt_model.dart';
import 'package:agentapp/data/model/response/reb_prepaid_receipt_model.dart';
import 'package:agentapp/data/model/response/statement_receipt_data_model.dart';
import 'package:agentapp/data/repository/statement_repo.dart';
import 'package:agentapp/helper/app_utlis.dart';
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
import 'package:pdf/widgets.dart' as pw;

class StatementController extends GetxController implements GetxService {
  StatementController({required this.statementRepo});

  final StatementRepo statementRepo;
  String ErrorMessage = "";
  late REBPrepaidReceiptModel _rebPrepaidReceiptModel;
  late REBPostpaidReceiptModel _rebPostpaidReceiptModel;
  late StatementReceiptDataModel _statementReceiptDataModel;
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
    // else if (checkReceiptConfigData(transactionType: transactionType)) {
    //   StatementReceipt(code: transactionType, txCode: trxCode);
    // }
    // if (transactionType == "BPDB Prepaid" || transactionType == "BPDBPR") {
    //   BPDBPRReceipt(trxId: trxCode);
    // } else if (transactionType == "Palli Bidyut Prepaid") {
    //   REBPrepaidReceipt(trxId: trxCode);
    // } else if (transactionType == "Palli Bidyut Postpaid") {
    //   REBPostpaidReceipt(trxId: trxCode);
    // } else if (transactionType == "DPDC Postpaid") {
    //   DPDCPostpaidReceipt(trxId: trxCode);
    // } else if (transactionType == "DPDC Prepaid") {
    //   DPDCPrepaidReceipt(trxId: trxCode);
    // }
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

  /// This method is used to check if transaction type is
  /// implemented on config data from server
  bool checkReceiptConfigData({String? transactionType}) {
    for (var i = 0; i < receiptConfigList.length; i++) {
      if (receiptConfigList[i].code == transactionType) {
        return true;
      }
    }
    return false;
  }

  /// Get the implemented receipt config data
  Future<Response> getReceiptConfigData() async {
    return statementRepo.getReceiptConfigData();
  }

  /// Generate REBPR PDF
  Future<void> generateREBPrepaidPdf(REBPrepaidReceiptModel model) async {
    pw.Widget pdfContent = REBPrepaidReceiptPDF(model);
    Map statementDetails = {"code": "REBPR"};
    generateReceiptPdf(pdfContent, statementDetails);
  }

  /// Generate REB Postpaid PDF
  Future<void> generateREBPostpaidPdf(REBPostpaidReceiptModel model) async {
    pw.Widget pdfContent = REBPostpaidReceiptPDF(model);
    Map statementDetails = {"code": "Palli Bidyut Postpaid"};
    generateReceiptPdf(pdfContent, statementDetails);
  }

  /// Generate Statement PDF
  Future<void> generateStatementPdf(
    StatementReceiptDataModel model,
    Map statementDetails,
  ) async {
    pw.Widget pdfContent = StatementReceiptPDF(model);
    generateReceiptPdf(pdfContent, statementDetails);
  }

  /// Generate DPDC Postpaid PDF
  Future<void> generateDPDCPostpaidPdf(DPDCPostPaidReceiptModel model) async {
    pw.Widget pdfContent = DPDCPostpaidReceiptPDF(model);
    Map statementDetails = {"code": "DPDCPO"};
    generateReceiptPdf(pdfContent, statementDetails);
  }

  /// Generate BPDBPR PDF
  Future<void> generateBPDBPRPdf(BPDBPRReceiptModel model) async {
    pw.Widget pdfContent = BPDBPRReceiptPDF(model);
    Map statementDetails = {"logo": model.logo};
    generateReceiptPdf(pdfContent, statementDetails);
  }

  /// Get BPDBPR Receipt
  void BPDBPRReceipt({required String trxId}) async {
    getProcessingDialog();
    update();

    Response response = await statementRepo.BPDBPRReceipt(trxId: trxId);

    if (response.statusCode == 200 && response.body != null) {
      Get.back();
      ErrorMessage = '';
      BPDBPRReceiptModel bpdbprReceiptModel = BPDBPRReceiptModel.fromJson(
        response.body,
      );

      generateBPDBPRPdf(bpdbprReceiptModel);
    } else if (response.statusCode != 406 && response.statusCode != 409) {
      Get.back(closeOverlays: true);
      String errorMessage =
          response.body?['message'] ?? "something_went_wrong".tr;
      getErrorDialog(this, errorMessage);
    }
    _isLoading = false;
    update();
  }

  /// Get Polli Bidyut Prepaid Receipt
  void REBPrepaidReceipt({required String trxId}) async {
    getProcessingDialog();
    update();
    Response response = await statementRepo.REBPrepaidReceipt(trxId: trxId);
    if (response.statusCode == 200 && response.body != null) {
      Get.back();
      ErrorMessage = '';
      _rebPrepaidReceiptModel = REBPrepaidReceiptModel.fromJson(response.body);
      generateREBPrepaidPdf(_rebPrepaidReceiptModel);
    } else if (response.statusCode != 406 && response.statusCode != 409) {
      Get.back(closeOverlays: true);
      getErrorDialog(
        this,
        response.body != null
            ? getResponseMessage(response)
            : "something_went_wrong".tr,
      );
    }
    _isLoading = false;
    update();
  }

  /// Get DPDC Postpaid Receipt
  void DPDCPostpaidReceipt({required String trxId}) async {
    getProcessingDialog();
    update();

    Response response = await statementRepo.DPDCPostPaidReceipt(trxId: trxId);
    if (response.statusCode == 200 && response.body != null) {
      ErrorMessage = '';
      DPDCPostPaidReceiptModel dpdcPostPaidReceiptModel =
          DPDCPostPaidReceiptModel.fromJson(response.body);

      /// Using Generate PDF Function from Statement Controller
      await generateDPDCPostpaidPdf(
        dpdcPostPaidReceiptModel,
      ).then((value) => Get.back());
    } else if (response.statusCode != 406 && response.statusCode != 409) {
      Get.back(closeOverlays: true);
      getErrorDialog(
        this,
        response.body != null
            ? getResponseMessage(response)
            : "something_went_wrong".tr,
      );
    }

    _isLoading = false;
    update();
  }

  /// Get DPDC Prepaid Receipt
  void DPDCPrepaidReceipt({required String trxId}) async {
    getProcessingDialog();
    update();

    Response response = await statementRepo.DPDCPrepaidReceipt(trxId: trxId);
    if (response.statusCode == 200 && response.body != null) {
      Get.back();
      ErrorMessage = '';

      DPDCPrePaidReceiptModel dpdcPrePaidReceiptModel =
          DPDCPrePaidReceiptModel.fromJson(response.body);

      generateDPDCPrepaidPdf(dpdcPrePaidReceiptModel);
    } else if (response.statusCode != 406 && response.statusCode != 409) {
      Get.back(closeOverlays: true);
      getErrorDialog(
        this,
        response.body != null
            ? getResponseMessage(response)
            : "something_went_wrong".tr,
      );
    }
    _isLoading = false;
    update();
  }

  /// Generate DPDC Prepaid PDF
  Future<void> generateDPDCPrepaidPdf(DPDCPrePaidReceiptModel model) async {
    pw.Widget pdfContent = DPDCPrepaidReceiptPDF(model);
    Map statementDetails = {"code": "DPDCPR"};
    generateReceiptPdf(pdfContent, statementDetails);
  }

  /// Get REB Postpaid Receipt
  void REBPostpaidReceipt({required String trxId}) async {
    getProcessingDialog();
    update();

    Response response = await statementRepo.REBPostpaidReceipt(trxId: trxId);
    if (response.statusCode == 200) {
      Get.back();
      ErrorMessage = '';
      _rebPostpaidReceiptModel = REBPostpaidReceiptModel.fromJson(
        response.body,
      );

      /// Using Generate PDF Function from Statement Controller
      Get.find<StatementController>().generateREBPostpaidPdf(
        _rebPostpaidReceiptModel,
      );
    } else if (response.statusCode != 406 && response.statusCode != 409) {
      Get.back(closeOverlays: true);
      getErrorDialog(
        this,
        response.body != null
            ? getResponseMessage(response)
            : "something_went_wrong".tr,
      );
    }
    _isLoading = false;
    update();
  }

  /// Get Statement Receipt
  void StatementReceipt({String? code, String? txCode}) async {
    getProcessingDialog();
    update();
    Response response = await statementRepo.StatementReceipt(
      code: code,
      txCode: txCode,
    );
    if (response.statusCode == 200 && response.body != null) {
      Get.back(closeOverlays: true);
      ErrorMessage = '';
      _statementReceiptDataModel = StatementReceiptDataModel.fromJson(
        response.body,
      );
      Map statementDetails = {"logo": _statementReceiptDataModel.logo};
      generateStatementPdf(_statementReceiptDataModel, statementDetails);
    } else if (response.statusCode != 406 && response.statusCode != 409) {
      Get.back(closeOverlays: true);
      getErrorDialog(
        this,
        response.body != null
            ? getResponseMessage(response)
            : "something_went_wrong".tr,
      );
    }
    _isLoading = false;
    update();
  }

  /// Determine what should do on PDF Button pressed in Statement Widget
  /// Here we are checking if statement transactionType is equal to our
  /// enum 'statementPDFType' and we are converting enum to string to compare it
  void onPDFDownloadButtonPressed({required StatementModel item}) {
    if (item.transactionType == "BPDB Prepaid" ||
        item.transactionType == "BPDBPR") {
      BPDBPRReceipt(trxId: item.txCode!);
    } else if (item.transactionType == "Palli Bidyut Prepaid") {
      REBPrepaidReceipt(trxId: item.txCode!);
    } else if (item.transactionType == "Palli Bidyut Postpaid") {
      REBPostpaidReceipt(trxId: item.txCode!);
    } else if (item.transactionType == "DPDC Postpaid") {
      DPDCPostpaidReceipt(trxId: item.txCode!);
    } else if (item.transactionType == "DPDC Prepaid") {
      DPDCPrepaidReceipt(trxId: item.txCode!);
    }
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

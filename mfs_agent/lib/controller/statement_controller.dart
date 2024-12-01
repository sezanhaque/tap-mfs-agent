import 'dart:async';

import 'package:agentapp/data/model/response/bpdb_prepaid_receipt_model.dart';
import 'package:agentapp/data/model/response/dpdc_postpaid_receipt_model.dart';
import 'package:agentapp/data/model/response/dpdc_prepaid_receipt_model.dart';
import 'package:agentapp/data/model/response/reb_postpaid_receipt_model.dart';
import 'package:agentapp/data/model/response/reb_prepaid_receipt_model.dart';
import 'package:agentapp/data/model/response/statement_receipt_data_model.dart';
import 'package:agentapp/data/repository/statement_repo.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/view/screens/home/statement_screen.dart';
import 'package:get/get.dart';
import 'package:pdf/widgets.dart' as pw;

class StatementController extends GetxController implements GetxService {
  final StatementRepo statementRepo;
  StatementController({required this.statementRepo});
  String ErrorMessage = "";
  late REBPrepaidReceiptModel _rebPrepaidReceiptModel;
  late REBPostpaidReceiptModel _rebPostpaidReceiptModel;
  late StatementReceiptDataModel _statementReceiptDataModel;
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  set isLoading(bool val) {
    if (val != _isLoading) {
      _isLoading = val;
    }
  }

  //Create an instance of ScreenshotController
  // ScreenshotController screenshotController = ScreenshotController();

  Future<Response> getStatement() async {
    return statementRepo.getStatementData();
  }

  /// Get the implemented receipt config data
  Future<Response> getReceiptConfigData() async {
    return statementRepo.getReceiptConfigData();
  }

  /// Generate REBPR PDF
  generateREBPrepaidPdf(REBPrepaidReceiptModel model) async {
    pw.Widget pdfcontent = REBPrepaidReceiptPDF(model);
    Map statementDetails = {
      "code": "REBPR",
    };
    generateReceiptPdf(pdfcontent, statementDetails);
  }

  /// Generate REB Postpaid PDF
  generateREBPostpaidPdf(REBPostpaidReceiptModel model) async {
    pw.Widget pdfcontent = REBPostpaidReceiptPDF(model);
    Map statementDetails = {
      "code": "Palli Bidyut Postpaid",
    };
    generateReceiptPdf(pdfcontent, statementDetails);
  }

  /// Generate Statement PDF
  generateStatementPdf(
      StatementReceiptDataModel model, Map statementDetails) async {
    pw.Widget pdfcontent = StatementReceiptPDF(model);
    generateReceiptPdf(pdfcontent, statementDetails);
  }

  /// Generate DPDC Postpaid PDF
  Future<void> generateDPDCPostpaidPdf(DPDCPostPaidReceiptModel model) async {
    pw.Widget pdfcontent = DPDCPostpaidReceiptPDF(model);
    Map statementDetails = {
      "code": "DPDCPO",
    };
    generateReceiptPdf(pdfcontent, statementDetails);
  }

  /// Generate BPDBPR PDF
  generateBPDBPRPdf(BPDBPRReceiptModel model) async {
    pw.Widget pdfcontent = BPDBPRReceiptPDF(model);
    Map statementDetails = {
      "logo": model.logo,
    };
    generateReceiptPdf(pdfcontent, statementDetails);
  }

  /// Get BPDBPR Receipt
  void BPDBPRReceipt(
      {required StatementPage that, required String trxId}) async {
    that.getProcessingDialog();
    update();

    Response response = await statementRepo.BPDBPRReceipt(trxId: trxId);

    if (response.statusCode == 200 && response.body != null) {
      Get.back();
      ErrorMessage = '';
      BPDBPRReceiptModel bpdbprReceiptModel =
          BPDBPRReceiptModel.fromJson(response.body);

      generateBPDBPRPdf(bpdbprReceiptModel);
    } else if (response.statusCode != 406 && response.statusCode != 409) {
      Get.back(closeOverlays: true);
      String errorMessage =
          response.body?['message'] ?? "something_went_wrong".tr;
      that.getErrorDialog(this, '$errorMessage');
    }
    _isLoading = false;
    update();
  }

  /// Get Polli Bidyut Prepaid Receipt
  void REBPrepaidReceipt(
      {required StatementPage that, required String trxId}) async {
    that.getProcessingDialog();
    update();
    Response response = await statementRepo.REBPrepaidReceipt(trxId: trxId);
    if (response.statusCode == 200 && response.body != null) {
      Get.back();
      ErrorMessage = '';
      _rebPrepaidReceiptModel = REBPrepaidReceiptModel.fromJson(response.body);
      generateREBPrepaidPdf(_rebPrepaidReceiptModel);
    } else if (response.statusCode != 406 && response.statusCode != 409) {
      Get.back(closeOverlays: true);
      that.getErrorDialog(
          this,
          response.body != null
              ? getResponseMessage(response)
              : "something_went_wrong".tr);
    }
    _isLoading = false;
    update();
  }

  /// Get DPDC Postpaid Receipt
  void DPDCPostpaidReceipt(
      {required StatementPage that, required String trxId}) async {
    that.getProcessingDialog();
    update();

    Response response = await statementRepo.DPDCPostPaidReceipt(trxId: trxId);
    if (response.statusCode == 200 && response.body != null) {
      ErrorMessage = '';
      DPDCPostPaidReceiptModel dpdcPostPaidReceiptModel =
          DPDCPostPaidReceiptModel.fromJson(response.body);

      /// Using Generate PDF Function from Statement Controller
      await generateDPDCPostpaidPdf(dpdcPostPaidReceiptModel)
          .then((value) => Get.back());
    } else if (response.statusCode != 406 && response.statusCode != 409) {
      Get.back(closeOverlays: true);
      that.getErrorDialog(
          this,
          response.body != null
              ? getResponseMessage(response)
              : "something_went_wrong".tr);
    }

    _isLoading = false;
    update();
  }

  /// Get DPDC Prepaid Receipt
  void DPDCPrepaidReceipt(
      {required StatementPage that, required String trxId}) async {
    that.getProcessingDialog();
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
      that.getErrorDialog(
          this,
          response.body != null
              ? getResponseMessage(response)
              : "something_went_wrong".tr);
    }
    _isLoading = false;
    update();
  }

  /// Generate DPDC Prepaid PDF
  generateDPDCPrepaidPdf(DPDCPrePaidReceiptModel model) async {
    pw.Widget pdfcontent = DPDCPrepaidReceiptPDF(model);
    Map statementDetails = {
      "code": "DPDCPR",
    };
    generateReceiptPdf(pdfcontent, statementDetails);
  }

  /// Get REB Postpaid Receipt
  void REBPostpaidReceipt(
      {required StatementPage that, required String trxId}) async {
    that.getProcessingDialog();
    update();

    Response response = await statementRepo.REBPostpaidReceipt(trxId: trxId);
    if (response.statusCode == 200) {
      Get.back();
      ErrorMessage = '';
      _rebPostpaidReceiptModel =
          REBPostpaidReceiptModel.fromJson(response.body);

      /// Using Generate PDF Function from Statement Controller
      Get.find<StatementController>()
          .generateREBPostpaidPdf(_rebPostpaidReceiptModel);
    } else if (response.statusCode != 406 && response.statusCode != 409) {
      Get.back(closeOverlays: true);
      that.getErrorDialog(
          this,
          response.body != null
              ? getResponseMessage(response)
              : "something_went_wrong".tr);
    }
    _isLoading = false;
    update();
  }

  /// Get Statement Receipt
  void StatementReceipt(
      {required StatementPage that, String? code, String? txCode}) async {
    that.getProcessingDialog();
    update();
    Response response =
        await statementRepo.StatementReceipt(code: code, txCode: txCode);
    if (response.statusCode == 200 && response.body != null) {
      Get.back();
      ErrorMessage = '';
      _statementReceiptDataModel =
          StatementReceiptDataModel.fromJson(response.body);
      Map statementDetails = {
        "logo": _statementReceiptDataModel.logo,
      };
      generateStatementPdf(_statementReceiptDataModel, statementDetails);
    } else if (response.statusCode != 406 && response.statusCode != 409) {
      Get.back(closeOverlays: true);
      that.getErrorDialog(
          this,
          response.body != null
              ? getResponseMessage(response)
              : "something_went_wrong".tr);
    }
    _isLoading = false;
    update();
  }
}

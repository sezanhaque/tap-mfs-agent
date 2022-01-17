import 'dart:async';
import 'dart:convert';

import 'package:agentapp/data/model/response/reb_prepaid_receipt_model.dart';
import 'package:agentapp/data/repository/statement_repo.dart';
import 'package:agentapp/data/repository/trns_repo.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/view/screens/home/statement_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:pdf/widgets.dart' as pw;

class StatementController extends GetxController implements GetxService {
  final StatementRepo statementRepo;
  final TrnsRepo trnsRepo;
  StatementController({@required this.statementRepo, @required this.trnsRepo});
  String ErrorMessage = "";
  REBPrepaidReceiptModel _rebPrepaidReceiptModel;
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  set isLoading(bool val) {
    if (val != _isLoading) {
      _isLoading = val;
    }
  }

  Future<Response> getStatement() async {
    return statementRepo.getStatementData();
  }

  generateREBPrepaidPdf(REBPrepaidReceiptModel model) async {
    pw.Widget pdfcontent = REBPrepaidReceiptPDF(model);
    generateReceiptPdf(pdfcontent);
  }

  /// Get Polli Bidyut Prepaid Receipt
  void REBPrepaidReceipt({StatementPage that, String trxId}) async {
    that.getProcessingDialog();
    update();
    Response response = await trnsRepo.REBPrepaidReceipt(trxId: trxId);
    if (response.statusCode == 200) {
      Get.back();
      ErrorMessage = '';
      _rebPrepaidReceiptModel = REBPrepaidReceiptModel.fromJson(response.body);
      generateREBPrepaidPdf(_rebPrepaidReceiptModel);
    } else {
      Get.back();
      var errorMessage = jsonDecode(response.body['message']);
      that.getErrorDialog(this, '${errorMessage['message']}');
    }
    _isLoading = false;
    update();
  }
}

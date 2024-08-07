import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:agentapp/data/model/response/bpdb_prepaid_receipt_model.dart';
import 'package:agentapp/data/model/response/dpdc_postpaid_receipt_model.dart';
import 'package:agentapp/data/model/response/dpdc_prepaid_receipt_model.dart';
import 'package:agentapp/data/model/response/reb_postpaid_receipt_model.dart';
import 'package:agentapp/data/model/response/reb_prepaid_receipt_model.dart';
import 'package:agentapp/data/model/response/statement_receipt_data_model.dart';
import 'package:agentapp/data/repository/statement_repo.dart';
import 'package:agentapp/data/repository/trns_repo.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/models/receipt_details/receipt_details_response_data_model.dart';
import 'package:agentapp/view/screens/home/statement_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gallery_saver/gallery_saver.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:screenshot/screenshot.dart';
// import 'package:screenshot/screenshot.dart';

class StatementController extends GetxController implements GetxService {
  final StatementRepo statementRepo;
  StatementController({@required this.statementRepo});
  String ErrorMessage = "";
  REBPrepaidReceiptModel _rebPrepaidReceiptModel;
  REBPostpaidReceiptModel _rebPostpaidReceiptModel;
  StatementReceiptDataModel _statementReceiptDataModel;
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
  generateDPDCPostpaidPdf(DPDCPostPaidReceiptModel model) async {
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
  void BPDBPRReceipt({StatementPage that, String trxId}) async {
    that.getProcessingDialog();
    update();

    Response response = await statementRepo.BPDBPRReceipt(trxId: trxId);

    if (response.statusCode == 200) {
      Get.back();
      ErrorMessage = '';
      BPDBPRReceiptModel bpdbprReceiptModel =
          BPDBPRReceiptModel.fromJson(response.body);

      generateBPDBPRPdf(bpdbprReceiptModel);
    } else {
      Get.back();
      var errorMessage = jsonDecode(response.body['message']);
      that.getErrorDialog(this, '${errorMessage['message']}');
    }
    _isLoading = false;
    update();
  }

  /// Get Polli Bidyut Prepaid Receipt
  void REBPrepaidReceipt({StatementPage that, String trxId}) async {
    that.getProcessingDialog();
    update();
    Response response = await statementRepo.REBPrepaidReceipt(trxId: trxId);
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

  /// Get DPDC Postpaid Receipt
  void DPDCPostpaidReceipt({StatementPage that, String trxId}) async {
    that.getProcessingDialog();
    update();

    Response response = await statementRepo.DPDCPostPaidReceipt(trxId: trxId);
    if (response.statusCode == 200) {
      Get.back();
      ErrorMessage = '';
      DPDCPostPaidReceiptModel dpdcPostPaidReceiptModel =
          DPDCPostPaidReceiptModel.fromJson(response.body);

      /// Using Generate PDF Function from Statement Controller
      generateDPDCPostpaidPdf(dpdcPostPaidReceiptModel);
    } else {
      Get.back();
      var errorMessage = jsonDecode(response.body['message']);
      that.getErrorDialog(this, '${errorMessage['message']}');
    }

    _isLoading = false;
    update();
  }

  /// Get DPDC Prepaid Receipt
  void DPDCPrepaidReceipt({StatementPage that, String trxId}) async {
    that.getProcessingDialog();
    update();

    Response response = await statementRepo.DPDCPrepaidReceipt(trxId: trxId);
    if (response.statusCode == 200) {
      Get.back();
      ErrorMessage = '';

      DPDCPrePaidReceiptModel dpdcPrePaidReceiptModel =
          DPDCPrePaidReceiptModel.fromJson(response.body);

      generateDPDCPrepaidPdf(dpdcPrePaidReceiptModel);
    } else {
      Get.back();
      var errorMessage = jsonDecode(response.body['message']);
      that.getErrorDialog(this, '${errorMessage['message']}');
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
  void REBPostpaidReceipt({StatementPage that, String trxId}) async {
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
    } else {
      Get.back();
      var errorMessage = jsonDecode(response.body['message']);
      that.getErrorDialog(this, '${errorMessage['message']}');
    }
    _isLoading = false;
    update();
  }

  /// Get Statement Receipt
  void StatementReceipt(
      {StatementPage that, String code, String txCode}) async {
    that.getProcessingDialog();
    update();
    Response response =
        await statementRepo.StatementReceipt(code: code, txCode: txCode);
    if (response.statusCode == 200) {
      Get.back();
      ErrorMessage = '';
      _statementReceiptDataModel =
          StatementReceiptDataModel.fromJson(response.body);
      Map statementDetails = {
        "logo": _statementReceiptDataModel.logo,
      };
      generateStatementPdf(_statementReceiptDataModel, statementDetails);
    } else {
      Get.back();
      var errorMessage = jsonDecode(response.body['message']);
      that.getErrorDialog(this, '${errorMessage['message']}');
    }
    _isLoading = false;
    update();
  }

  Map<String, dynamic> demoResponse = {
    "responseCode": "000",
    "responseType": "SUCCESS",
    "responseMessage": "SUCCESS",
    "billingData": [
      {
        "billDetails": [
          {"label": "Bill Amount", "value": "1470.0"},
          {"label": "Service Charge", "value": "14.7"},
          {"label": "Total Paid Amount", "value": "1484.7"},
          {"label": "Payment Date", "value": "2024-06-24 16:17:41"},
          {"label": "tap Account", "value": "8801711227180"},
          {"label": "Transaction ID", "value": "SPOWA02LR5TFLE"}
        ],
        "title": "Payment Information"
      },
      {
        "billDetails": [
          {
            "label": "Organization Name",
            "value": "Bangladesh Navy School & College, Chittagong"
          },
          {"label": "Student ID", "value": "BDSFAJO643"},
          {"label": "Bill Month-Year", "value": "Jul-3924"},
          {"label": "Bill Amount", "value": "1470.0"}
        ],
        "title": "Billing Information"
      }
    ],
    "logo": "BNSCC.jpg"
  };

  ScreenshotController screenshotController = ScreenshotController();

  /// Get Receipt Details
  void ReceiptDetails(BuildContext context, globalKey,
      {StatementPage that, String trxId}) async {
    // that.getProcessingDialog();
    // update();

    ReceiptDetailsResponseDataModel responseDataModel =
        ReceiptDetailsResponseDataModel.fromJson(demoResponse);

    // screenshotController
    //     .capture(delay: Duration(milliseconds: 10))
    //     .then((capturedImage) async {
    //   ShowCapturedWidget(context, capturedImage);
    // }).catchError((onError) {
    //   print(onError);
    // });

    // Uint8List pngBytes = await captureWidget(globalKey);
    // final String dir = (await getApplicationDocumentsDirectory()).path;
    // final String fullPath = '$dir/screenshot.png';
    // File file = File(fullPath);
    // await file.writeAsBytes(pngBytes);

    final image = await screenshotController.capture();
    if (image != null) {
      String fileName = DateTime.now().microsecondsSinceEpoch.toString();
      final directory = await getApplicationDocumentsDirectory();
      final imagePath = '${directory.path}/$fileName';
      final imageFile = File(imagePath);
      await imageFile.writeAsBytes(image);

      // screenshotController.captureAndSave(imagePath,
      //     fileName: fileName);

      await GallerySaver.saveImage(imageFile.path).then((bool success) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Image saved to gallery successfully!'),
        ));
      });

      showDialog(
        useSafeArea: false,
        context: context,
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: Text("Captured widget screenshot"),
          ),
          body: Center(child: Image.memory(image)),
        ),
      );
    }

    print(
        "Receipt data: ${responseDataModel.billingData[0].billDetails[0].value}");

    // _isLoading = false;
    // update();
  }

  Future<dynamic> ShowCapturedWidget(
      BuildContext context, Uint8List capturedImage) {
    return showDialog(
      useSafeArea: false,
      context: context,
      builder: (context) => Scaffold(
        appBar: AppBar(
          title: Text("Captured widget screenshot"),
        ),
        body: Center(child: Image.memory(capturedImage)),
      ),
    );
  }

  Future<Uint8List> captureWidget(globalKey) async {
    final RenderRepaintBoundary boundary =
        globalKey.currentContext.findRenderObject();

    final ui.Image image = await boundary.toImage();

    final ByteData byteData =
        await image.toByteData(format: ui.ImageByteFormat.png);

    final Uint8List pngBytes = byteData.buffer.asUint8List();

    return pngBytes;
  }

  // _saved(File image) async {
  //   // final result = await ImageGallerySaver.save(image.readAsBytesSync());
  //   print("File Saved to Gallery");
  // }

  Future<void> _generateImage() async {
    GlobalKey _globalKey = GlobalKey();

    RenderRepaintBoundary boundary =
        _globalKey.currentContext.findRenderObject() as RenderRepaintBoundary;
    ui.Image image = await boundary.toImage();
    ByteData byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    Uint8List pngBytes = byteData.buffer.asUint8List();

    // You can now save the image as a file or do whatever you need with the image data
    // For example, saving to a file:
    final String dir = (await getApplicationDocumentsDirectory()).path;
    final String fullPath = '$dir/screenshot.png';
    File file = File(fullPath);
    await file.writeAsBytes(pngBytes);
  }
}

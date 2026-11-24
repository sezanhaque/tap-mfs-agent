// ignore_for_file: non_constant_identifier_names

import 'dart:convert';
import 'dart:io';

import 'package:agentapp/data/model/response/bpdb_prepaid_receipt_model.dart';
import 'package:agentapp/data/model/response/device_info.dart';
import 'package:agentapp/data/model/response/dpdc_postpaid_receipt_model.dart';
import 'package:agentapp/data/model/response/dpdc_prepaid_receipt_model.dart';
import 'package:agentapp/data/model/response/reb_postpaid_receipt_model.dart';
import 'package:agentapp/data/model/response/reb_prepaid_receipt_model.dart';
import 'package:agentapp/data/model/response/statement_receipt_data_model.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/services/device_identifier_service.dart';
import 'package:agentapp/services/image_service.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
// import 'package:agentapp/view/commonComponents/custom_dialog.dart'; // For the disabled camera disclosure.
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../util/security_utils.dart';
import 'colors_utils.dart';

Future<pw.Font> loadFont() async {
  final fontData = await rootBundle.load('assets/font/Roboto-Regular.ttf');
  return pw.Font.ttf(fontData);
}

Future<void> generateReceiptPdf(pw.Widget content, Map statementDetails) async {
  final baseFront = await loadFont();

  final pdf = pw.Document(theme: pw.ThemeData.withFont(base: baseFront));

  var footerImage = pw.MemoryImage(
    (await rootBundle.load(ImageConstants.FOOTER_PDF_PNG)).buffer.asUint8List(),
  );
  var tapLogo = pw.MemoryImage(
    (await rootBundle.load(ImageConstants.TAP_LOGO)).buffer.asUint8List(),
  );

  pw.MemoryImage logo;

  /// If the Receipt is for REBPR then use the local logo
  if (statementDetails['code'] == "REBPR") {
    logo = pw.MemoryImage(
      (await rootBundle.load(ImageConstants.REB_LOGO)).buffer.asUint8List(),
    );
  } else if (statementDetails['code'] == "Palli Bidyut Postpaid") {
    logo = pw.MemoryImage(
      (await rootBundle.load(ImageConstants.REB_LOGO)).buffer.asUint8List(),
    );
  } else if (statementDetails['code'] == "DPDCPO" ||
      statementDetails['code'] == "DPDCPR") {
    logo = pw.MemoryImage(
      (await rootBundle.load(ImageConstants.DPDC_LOGO)).buffer.asUint8List(),
    );
  }

  /// Else get the logo url from response
  else {
    Uint8List bytes = (await NetworkAssetBundle(
      Uri.parse(statementDetails['logo']),
    ).load(statementDetails['logo'])).buffer.asUint8List();
    logo = pw.MemoryImage(bytes);
  }

  pdf.addPage(
    pw.Page(
      margin: pw.EdgeInsets.all(0),
      pageFormat: PdfPageFormat(1800, 2800),
      build: (pw.Context context) {
        return pw.LayoutBuilder(
          builder: (lcontext, pw.BoxConstraints? lconstraints) =>
              pw.Container(
                child: pw.Stack(
                  children: [
                    pw.Container(
                      child: pw.Column(
                        mainAxisAlignment: pw.MainAxisAlignment.start,
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Container(
                            alignment: pw.Alignment.center,
                            height: 400,
                            padding: pw.EdgeInsets.only(
                              top: 20,
                              left: 60,
                              bottom: 20,
                              right: 60,
                            ),
                            color: PdfColor.fromInt(
                                REBPrepaidReceiptHeaderColor),
                            child: pw.Row(
                              children: [
                                pw.Expanded(
                                  flex: 40,
                                  child: pw.Container(
                                    alignment: pw.Alignment.center,
                                    // color: PdfColors.red,
                                    child: pw.Row(
                                      children: [

                                        /// TAP Logo
                                        pw.Image(
                                          tapLogo,
                                          alignment: pw.Alignment.center,
                                          width: lconstraints!.maxWidth * .12,
                                          fit: pw.BoxFit.fitWidth,
                                        ),

                                        /// Green bar
                                        pw.Padding(
                                          padding: pw.EdgeInsets.only(
                                            left: 80,
                                            top: 50,
                                            bottom: 50,
                                            right: 80,
                                          ),
                                          child: pw.Container(
                                            width: 5,
                                            color: PdfColor.fromInt(
                                              REBPrepaidReceiptHeaderTextColor,
                                            ),
                                          ),
                                        ),

                                        /// REB Logo
                                        pw.Image(
                                          logo,
                                          alignment: pw.Alignment.center,
                                          width: lconstraints.maxWidth * .10,
                                          height: lconstraints.maxHeight * .08,
                                          fit: pw.BoxFit.fill,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                pw.Expanded(
                                  flex: 60,
                                  child: pw.Container(
                                    alignment: pw.Alignment.center,
                                    // color: PdfColors.blue,
                                    child: pw.Row(
                                      mainAxisAlignment: pw.MainAxisAlignment
                                          .end,
                                      crossAxisAlignment: pw.CrossAxisAlignment
                                          .end,
                                      children: [
                                        pw.Text(
                                          "Money Receipt",
                                          textAlign: pw.TextAlign.right,
                                          style: pw.TextStyle(
                                            fontSize: 100,
                                            color: PdfColor.fromInt(
                                              REBPrepaidReceiptHeaderTextColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          pw.Container(
                            height: 15,
                            color: PdfColor.fromInt(PrimaryColor.toARGB32()),
                          ),
                          pw.Expanded(
                            child: pw.Container(
                              padding: pw.EdgeInsets.all(57),
                              child: content,
                            ),
                          ),
                        ],
                      ),
                    ),

                    /// Footer Image
                    pw.Positioned.fill(
                      child: pw.Image(
                        footerImage,
                        alignment: pw.Alignment(-1, -1),
                        width: lconstraints.maxWidth * .50,
                        fit: pw.BoxFit.fitWidth,
                      ),
                    ),
                  ],
                ),
              ),
        ); // Center
      },
    ),
  ); // Page

  final Uint8List imageBytes = await pdf.save();
  final File file = await ImageService.createFile(
    fileName: "TAP_Receipt_",
    imageBytes: imageBytes,
    extension: ".pdf",
  );

  await ImageService.openFile(file: file);
}

/// Get Polli Bidyut Prepaid PDF Widget
pw.Widget REBPrepaidReceiptPDF(REBPrepaidReceiptModel model) {
  return pw.Padding(
    padding: pw.EdgeInsets.only(
      left: AppLeftPadding,
      right: AppRightPadding,
      top: 50,
    ),
    child: pw.Column(
      mainAxisAlignment: pw.MainAxisAlignment.start,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [

        /// Billing Information
        pw.Column(
          children: [
            pw.Container(
              padding: pw.EdgeInsets.only(left: 10),
              alignment: pw.Alignment(-1, 0),
              child: pw.Text(
                "Billing Information",
                textAlign: pw.TextAlign.left,
                style: pw.TextStyle(
                  fontSize: 70,
                  color: PdfColor.fromInt(COLOR_INPUT_TEXT.toARGB32()),
                ),
              ),
            ),
            pw.SizedBox(height: 30),
            pw.Container(
              height: 2,
              color: PdfColor.fromInt(SubTextColor.toARGB32()),
            ),
          ],
        ),
        pw.SizedBox(height: 40),
        pw.Container(
          width: (SizeConfig.screenWidth! * 5),
          decoration: pw.BoxDecoration(
            color: PdfColor.fromInt(COLOR_INPUT_TEXT_BACKGROUND.toARGB32()),
            border: pw.Border.all(
              width: 1,
              color: PdfColor.fromInt(TextFieldBorderColor.toARGB32()),
            ),
            borderRadius: pw.BorderRadius.circular(40),
          ),
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(
              top: 30.0,
              bottom: 30.0,
              left: 30.0,
              right: 30.0,
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [

                /// Details
                pw.Expanded(
                  flex: 50,
                  child: pw.Container(
                    // color: Colors.red,
                    child: pw.Column(
                      mainAxisAlignment: pw.MainAxisAlignment.center,
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          "Organization Name",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "Meter Number",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "Customer Name",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "Bill Amount",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                pw.Expanded(
                  flex: 50,
                  child: pw.Container(
                    // color: Colors.blue,
                    child: pw.Column(
                      mainAxisAlignment: pw.MainAxisAlignment.center,
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          model.organizationName!,
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          model.meterNumber!,
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          model.customerName != null
                              ? model.customerName!
                              : '-',
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "BDT ${model.billAmount!}",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        /// Payment Details
        pw.SizedBox(height: 70),
        pw.Column(
          children: [
            pw.Container(
              padding: pw.EdgeInsets.only(left: 10),
              alignment: pw.Alignment(-1, 0),
              child: pw.Text(
                "Payment Information",
                textAlign: pw.TextAlign.left,
                style: pw.TextStyle(
                  fontSize: 70,
                  color: PdfColor.fromInt(COLOR_INPUT_TEXT.toARGB32()),
                ),
              ),
            ),
            pw.SizedBox(height: 30),
            pw.Container(
              height: 2,
              color: PdfColor.fromInt(SubTextColor.toARGB32()),
            ),
          ],
        ),
        pw.SizedBox(height: 40),
        pw.Container(
          width: (SizeConfig.screenWidth! * 5),
          decoration: pw.BoxDecoration(
            color: PdfColor.fromInt(COLOR_INPUT_TEXT_BACKGROUND.toARGB32()),
            border: pw.Border.all(
              width: 1,
              color: PdfColor.fromInt(TextFieldBorderColor.toARGB32()),
            ),
            borderRadius: pw.BorderRadius.circular(40),
          ),
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(
              top: 30.0,
              bottom: 30.0,
              left: 30.0,
              right: 30.0,
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [

                /// Details
                pw.Expanded(
                  flex: 50,
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        "Payment Date",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Tap Account",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Transaction ID",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Token",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Sequence Number",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                pw.Expanded(
                  flex: 50,
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        model.paymentDate!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.tapAccountNumber!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.transactionId!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.token!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.sequenceNumber!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// Get REB Postpaid PDF Widget
pw.Widget REBPostpaidReceiptPDF(REBPostpaidReceiptModel model) {
  return pw.Padding(
    padding: pw.EdgeInsets.only(
      left: AppLeftPadding,
      right: AppRightPadding,
      top: 50,
    ),
    child: pw.Column(
      mainAxisAlignment: pw.MainAxisAlignment.start,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [

        /// Billing Information
        pw.Column(
          children: [
            pw.Container(
              padding: pw.EdgeInsets.only(left: 10),
              alignment: pw.Alignment(-1, 0),
              child: pw.Text(
                "Billing Information",
                textAlign: pw.TextAlign.left,
                style: pw.TextStyle(
                  fontSize: 70,
                  color: PdfColor.fromInt(COLOR_INPUT_TEXT.toARGB32()),
                ),
              ),
            ),
            pw.SizedBox(height: 30),
            pw.Container(
              height: 2,
              color: PdfColor.fromInt(SubTextColor.toARGB32()),
            ),
          ],
        ),
        pw.SizedBox(height: 40),
        pw.Container(
          width: (SizeConfig.screenWidth! * 5),
          decoration: pw.BoxDecoration(
            color: PdfColor.fromInt(COLOR_INPUT_TEXT_BACKGROUND.toARGB32()),
            border: pw.Border.all(
              width: 1,
              color: PdfColor.fromInt(TextFieldBorderColor.toARGB32()),
            ),
            borderRadius: pw.BorderRadius.circular(40),
          ),
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(
              top: 30.0,
              bottom: 30.0,
              left: 30.0,
              right: 30.0,
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [

                /// Details
                pw.Expanded(
                  flex: 50,
                  child: pw.Container(
                    // color: Colors.red,
                    child: pw.Column(
                      mainAxisAlignment: pw.MainAxisAlignment.center,
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          "Organization Name",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "SMS Account Number",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "Location Code",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "Bill Number",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "Bill Month-Year",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "Bill Amount",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                pw.Expanded(
                  flex: 50,
                  child: pw.Container(
                    // color: Colors.blue,
                    child: pw.Column(
                      mainAxisAlignment: pw.MainAxisAlignment.center,
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          model.organizationName!,
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          model.smsAccountNumber!,
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          model.location!,
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          model.billno!,
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          '${model.billMonth!}-${model.billYear!}',
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          model.billAmount!,
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        /// Payment Details
        pw.SizedBox(height: 70),
        pw.Column(
          children: [
            pw.Container(
              padding: pw.EdgeInsets.only(left: 10),
              alignment: pw.Alignment(-1, 0),
              child: pw.Text(
                "Payment Information",
                textAlign: pw.TextAlign.left,
                style: pw.TextStyle(
                  fontSize: 70,
                  color: PdfColor.fromInt(COLOR_INPUT_TEXT.toARGB32()),
                ),
              ),
            ),
            pw.SizedBox(height: 30),
            pw.Container(
              height: 2,
              color: PdfColor.fromInt(SubTextColor.toARGB32()),
            ),
          ],
        ),
        pw.SizedBox(height: 40),
        pw.Container(
          width: (SizeConfig.screenWidth! * 5),
          decoration: pw.BoxDecoration(
            color: PdfColor.fromInt(COLOR_INPUT_TEXT_BACKGROUND.toARGB32()),
            border: pw.Border.all(
              width: 1,
              color: PdfColor.fromInt(TextFieldBorderColor.toARGB32()),
            ),
            borderRadius: pw.BorderRadius.circular(40),
          ),
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(
              top: 30.0,
              bottom: 30.0,
              left: 30.0,
              right: 30.0,
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [

                /// Details
                pw.Expanded(
                  flex: 50,
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        "Bill Amount",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Service Charge",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Total Paid Amount",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Payment Date",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "tap Account",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Transaction ID",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                pw.Expanded(
                  flex: 50,
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        model.billAmount!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.serviceCharge!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.totalPaidAmount!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.paymentDate!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.tapAccountNumber!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.transactionId!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// Get Statement PDF Widget
pw.Widget StatementReceiptPDF(StatementReceiptDataModel model) {
  return pw.Padding(
    padding: pw.EdgeInsets.only(
      left: AppLeftPadding,
      right: AppRightPadding,
      top: 50,
    ),
    child: pw.Column(
      mainAxisAlignment: pw.MainAxisAlignment.start,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [

        /// Billing Information
        pw.Column(
          children: [
            pw.Container(
              padding: pw.EdgeInsets.only(left: 10),
              alignment: pw.Alignment(-1, 0),
              child: pw.Text(
                "billing_information".tr,
                textAlign: pw.TextAlign.left,
                style: pw.TextStyle(
                  fontSize: 70,
                  color: PdfColor.fromInt(COLOR_INPUT_TEXT.toARGB32()),
                ),
              ),
            ),
            pw.SizedBox(height: 30),
            pw.Container(
              height: 2,
              color: PdfColor.fromInt(SubTextColor.toARGB32()),
            ),
          ],
        ),
        pw.SizedBox(height: 40),
        pw.Container(
          width: (SizeConfig.screenWidth! * 5),
          decoration: pw.BoxDecoration(
            color: PdfColor.fromInt(COLOR_INPUT_TEXT_BACKGROUND.toARGB32()),
            border: pw.Border.all(
              width: 1,
              color: PdfColor.fromInt(TextFieldBorderColor.toARGB32()),
            ),
            borderRadius: pw.BorderRadius.circular(40),
          ),
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(
              top: 30.0,
              bottom: 30.0,
              left: 30.0,
              right: 30.0,
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [

                /// Details
                pw.Expanded(
                  flex: 50,
                  child: pw.Container(
                    // color: Colors.red,
                    child: pw.Column(
                      mainAxisAlignment: pw.MainAxisAlignment.center,
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        for (var iterate
                        in model.billingInformation["billDetails"]) ...[
                          pw.Text(
                            iterate['label'],
                            style: pw.TextStyle(
                              fontSize: 40,
                              color: PdfColor.fromInt(
                                REBPrepaidReceiptHeaderTextColor,
                              ),
                            ),
                          ),
                          pw.SizedBox(height: 8),
                        ],
                      ],
                    ),
                  ),
                ),

                pw.Expanded(
                  flex: 50,
                  child: pw.Container(
                    // color: Colors.blue,
                    child: pw.Column(
                      mainAxisAlignment: pw.MainAxisAlignment.center,
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        for (var iterate
                        in model.billingInformation["billDetails"]) ...[
                          pw.Text(
                            iterate['value'] == "" ? "-" : iterate['value'],
                            style: pw.TextStyle(
                              fontSize: 40,
                              color: PdfColor.fromInt(SubTextColor.toARGB32()),
                            ),
                          ),
                          pw.SizedBox(height: 8),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        /// Payment Details
        pw.SizedBox(height: 70),
        pw.Column(
          children: [
            pw.Container(
              padding: pw.EdgeInsets.only(left: 10),
              alignment: pw.Alignment(-1, 0),
              child: pw.Text(
                "payment_information".tr,
                textAlign: pw.TextAlign.left,
                style: pw.TextStyle(
                  fontSize: 70,
                  color: PdfColor.fromInt(COLOR_INPUT_TEXT.toARGB32()),
                ),
              ),
            ),
            pw.SizedBox(height: 30),
            pw.Container(
              height: 2,
              color: PdfColor.fromInt(SubTextColor.toARGB32()),
            ),
          ],
        ),
        pw.SizedBox(height: 40),
        pw.Container(
          width: (SizeConfig.screenWidth! * 5),
          decoration: pw.BoxDecoration(
            color: PdfColor.fromInt(COLOR_INPUT_TEXT_BACKGROUND.toARGB32()),
            border: pw.Border.all(
              width: 1,
              color: PdfColor.fromInt(TextFieldBorderColor.toARGB32()),
            ),
            borderRadius: pw.BorderRadius.circular(40),
          ),
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(
              top: 30.0,
              bottom: 30.0,
              left: 30.0,
              right: 30.0,
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [

                /// Details
                pw.Expanded(
                  flex: 50,
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      for (String key in model.paymentInformation.keys) ...[
                        pw.Text(
                          key
                              .toString()
                              .split(RegExp(r"(?<=[a-z])(?=[A-Z])"))
                              .join(" ")
                              .capitalizeFirstLetter(),
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                      ],
                    ],
                  ),
                ),

                pw.Expanded(
                  flex: 50,
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      for (String key in model.paymentInformation.keys) ...[
                        pw.Text(
                          model.paymentInformation[key] == ""
                              ? "-"
                              : model.paymentInformation[key],
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// Get DPDC Postpaid PDF Widget
pw.Widget DPDCPostpaidReceiptPDF(DPDCPostPaidReceiptModel model) {
  return pw.Padding(
    padding: pw.EdgeInsets.only(
      left: AppLeftPadding,
      right: AppRightPadding,
      top: 50,
    ),
    child: pw.Column(
      mainAxisAlignment: pw.MainAxisAlignment.start,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [

        /// Billing Information
        pw.Column(
          children: [
            pw.Container(
              padding: pw.EdgeInsets.only(left: 10),
              alignment: pw.Alignment(-1, 0),
              child: pw.Text(
                "Billing Information",
                textAlign: pw.TextAlign.left,
                style: pw.TextStyle(
                  fontSize: 70,
                  color: PdfColor.fromInt(COLOR_INPUT_TEXT.toARGB32()),
                ),
              ),
            ),
            pw.SizedBox(height: 30),
            pw.Container(
              height: 2,
              color: PdfColor.fromInt(SubTextColor.toARGB32()),
            ),
          ],
        ),
        pw.SizedBox(height: 40),
        pw.Container(
          width: (SizeConfig.screenWidth! * 5),
          decoration: pw.BoxDecoration(
            color: PdfColor.fromInt(COLOR_INPUT_TEXT_BACKGROUND.toARGB32()),
            border: pw.Border.all(
              width: 1,
              color: PdfColor.fromInt(TextFieldBorderColor.toARGB32()),
            ),
            borderRadius: pw.BorderRadius.circular(40),
          ),
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(
              top: 30.0,
              bottom: 30.0,
              left: 30.0,
              right: 30.0,
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [

                /// Details
                pw.Expanded(
                  flex: 50,
                  child: pw.Container(
                    // color: Colors.red,
                    child: pw.Column(
                      mainAxisAlignment: pw.MainAxisAlignment.center,
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          "Organization Name",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "Customer Number",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "Location Code",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "Bill Number",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "Bill Month-Year",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "Customer Name",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "Bill Amount",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                pw.Expanded(
                  flex: 50,
                  child: pw.Container(
                    // color: Colors.blue,
                    child: pw.Column(
                      mainAxisAlignment: pw.MainAxisAlignment.center,
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          model.organizationName!,
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          model.customerNumber!,
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          model.locationCode!,
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          model.billNumber!,
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          model.billMonth!,
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          model.customerName!,
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          model.billAmount!,
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        /// Payment Details
        pw.SizedBox(height: 70),
        pw.Column(
          children: [
            pw.Container(
              padding: pw.EdgeInsets.only(left: 10),
              alignment: pw.Alignment(-1, 0),
              child: pw.Text(
                "Payment Information",
                textAlign: pw.TextAlign.left,
                style: pw.TextStyle(
                  fontSize: 70,
                  color: PdfColor.fromInt(COLOR_INPUT_TEXT.toARGB32()),
                ),
              ),
            ),
            pw.SizedBox(height: 30),
            pw.Container(
              height: 2,
              color: PdfColor.fromInt(SubTextColor.toARGB32()),
            ),
          ],
        ),
        pw.SizedBox(height: 40),
        pw.Container(
          width: (SizeConfig.screenWidth! * 5),
          decoration: pw.BoxDecoration(
            color: PdfColor.fromInt(COLOR_INPUT_TEXT_BACKGROUND.toARGB32()),
            border: pw.Border.all(
              width: 1,
              color: PdfColor.fromInt(TextFieldBorderColor.toARGB32()),
            ),
            borderRadius: pw.BorderRadius.circular(40),
          ),
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(
              top: 30.0,
              bottom: 30.0,
              left: 30.0,
              right: 30.0,
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [

                /// Details
                pw.Expanded(
                  flex: 50,
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        "Bill Amount",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Service Charge",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Total Paid Amount",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Payment Date",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "tap Account",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Transaction ID",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                pw.Expanded(
                  flex: 50,
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        model.billAmount!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.serviceCharge!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.totalPaidAmount!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.paymentDate!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.tapAccount!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.transactionId!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// Get DPDC Prepaid PDF Widget
pw.Widget DPDCPrepaidReceiptPDF(DPDCPrePaidReceiptModel model) {
  return pw.Padding(
    padding: pw.EdgeInsets.only(
      left: AppLeftPadding,
      right: AppRightPadding,
      top: 50,
    ),
    child: pw.Column(
      mainAxisAlignment: pw.MainAxisAlignment.start,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [

        /// Billing Information
        pw.Column(
          children: [
            pw.Container(
              padding: pw.EdgeInsets.only(left: 10),
              alignment: pw.Alignment(-1, 0),
              child: pw.Text(
                "Billing Information",
                textAlign: pw.TextAlign.left,
                style: pw.TextStyle(
                  fontSize: 70,
                  color: PdfColor.fromInt(COLOR_INPUT_TEXT.toARGB32()),
                ),
              ),
            ),
            pw.SizedBox(height: 30),
            pw.Container(
              height: 2,
              color: PdfColor.fromInt(SubTextColor.toARGB32()),
            ),
          ],
        ),
        pw.SizedBox(height: 40),
        pw.Container(
          width: (SizeConfig.screenWidth! * 5),
          decoration: pw.BoxDecoration(
            color: PdfColor.fromInt(COLOR_INPUT_TEXT_BACKGROUND.toARGB32()),
            border: pw.Border.all(
              width: 1,
              color: PdfColor.fromInt(TextFieldBorderColor.toARGB32()),
            ),
            borderRadius: pw.BorderRadius.circular(40),
          ),
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(
              top: 30.0,
              bottom: 30.0,
              left: 30.0,
              right: 30.0,
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [

                /// Details
                pw.Expanded(
                  flex: 50,
                  child: pw.Container(
                    // color: Colors.red,
                    child: pw.Column(
                      mainAxisAlignment: pw.MainAxisAlignment.center,
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          "Organization Name",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "Customer No",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "Meter Number",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "Customer Name",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "Total Bill Amount",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                pw.Expanded(
                  flex: 50,
                  child: pw.Container(
                    // color: Colors.blue,
                    child: pw.Column(
                      mainAxisAlignment: pw.MainAxisAlignment.center,
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          model.organizationName!,
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          model.customerNo!,
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          model.meterNumber!,
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          model.customerName!,
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          model.totalBillAmount!,
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        /// Electricity Cost Breakdown
        pw.SizedBox(height: 70),
        pw.Column(
          children: [
            pw.Container(
              padding: pw.EdgeInsets.only(left: 10),
              alignment: pw.Alignment(-1, 0),
              child: pw.Text(
                "Electricity Cost Breakdown",
                textAlign: pw.TextAlign.left,
                style: pw.TextStyle(
                  fontSize: 70,
                  color: PdfColor.fromInt(COLOR_INPUT_TEXT.toARGB32()),
                ),
              ),
            ),
            pw.SizedBox(height: 30),
            pw.Container(
              height: 2,
              color: PdfColor.fromInt(SubTextColor.toARGB32()),
            ),
          ],
        ),
        pw.SizedBox(height: 40),
        pw.Container(
          width: (SizeConfig.screenWidth! * 5),
          decoration: pw.BoxDecoration(
            color: PdfColor.fromInt(COLOR_INPUT_TEXT_BACKGROUND.toARGB32()),
            border: pw.Border.all(
              width: 1,
              color: PdfColor.fromInt(TextFieldBorderColor.toARGB32()),
            ),
            borderRadius: pw.BorderRadius.circular(40),
          ),
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(
              top: 30.0,
              bottom: 30.0,
              left: 30.0,
              right: 30.0,
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [

                /// Details
                pw.Expanded(
                  flex: 50,
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        "Energy Cost",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Demand Charge",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Meter Rent",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Rebate (1%)",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "VAT (4%)",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Paid Debt.",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Gross Amount",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                pw.Expanded(
                  flex: 50,
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        model.energyCost!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.demandCharge!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.meterRent!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.rebate!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.vat!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.paidDebt!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.grossAmount!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        /// Payment Details
        pw.SizedBox(height: 70),
        pw.Column(
          children: [
            pw.Container(
              padding: pw.EdgeInsets.only(left: 10),
              alignment: pw.Alignment(-1, 0),
              child: pw.Text(
                "Payment Information",
                textAlign: pw.TextAlign.left,
                style: pw.TextStyle(
                  fontSize: 70,
                  color: PdfColor.fromInt(COLOR_INPUT_TEXT.toARGB32()),
                ),
              ),
            ),
            pw.SizedBox(height: 30),
            pw.Container(
              height: 2,
              color: PdfColor.fromInt(SubTextColor.toARGB32()),
            ),
          ],
        ),
        pw.SizedBox(height: 40),
        pw.Container(
          width: (SizeConfig.screenWidth! * 5),
          decoration: pw.BoxDecoration(
            color: PdfColor.fromInt(COLOR_INPUT_TEXT_BACKGROUND.toARGB32()),
            border: pw.Border.all(
              width: 1,
              color: PdfColor.fromInt(TextFieldBorderColor.toARGB32()),
            ),
            borderRadius: pw.BorderRadius.circular(40),
          ),
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(
              top: 30.0,
              bottom: 30.0,
              left: 30.0,
              right: 30.0,
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [

                /// Details
                pw.Expanded(
                  flex: 50,
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        "Paid Amount",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Service Charge",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Payment Date",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "tap Account",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Transaction ID",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Token Number",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Sequence Number",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                pw.Expanded(
                  flex: 50,
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        model.paidAmount!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.serviceCharge!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.paymentDate!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.tapAccountNumber!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.transactionId!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.token!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.sequenceNumber!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// Get BPDB Prepaid PDF Widget
pw.Widget BPDBPRReceiptPDF(BPDBPRReceiptModel model) {
  bool tokenContainsComma = model.token!.contains(",");

  return pw.Padding(
    padding: pw.EdgeInsets.only(
      left: AppLeftPadding,
      right: AppRightPadding,
      top: 50,
    ),
    child: pw.Column(
      mainAxisAlignment: pw.MainAxisAlignment.start,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [

        /// Billing Information
        pw.Column(
          children: [
            pw.Container(
              padding: pw.EdgeInsets.only(left: 10),
              alignment: pw.Alignment(-1, 0),
              child: pw.Text(
                "Billing Information",
                textAlign: pw.TextAlign.left,
                style: pw.TextStyle(
                  fontSize: 70,
                  color: PdfColor.fromInt(COLOR_INPUT_TEXT.toARGB32()),
                ),
              ),
            ),
            pw.SizedBox(height: 30),
            pw.Container(
              height: 2,
              color: PdfColor.fromInt(SubTextColor.toARGB32()),
            ),
          ],
        ),
        pw.SizedBox(height: 40),
        pw.Container(
          width: (SizeConfig.screenWidth! * 5),
          decoration: pw.BoxDecoration(
            color: PdfColor.fromInt(COLOR_INPUT_TEXT_BACKGROUND.toARGB32()),
            border: pw.Border.all(
              width: 1,
              color: PdfColor.fromInt(TextFieldBorderColor.toARGB32()),
            ),
            borderRadius: pw.BorderRadius.circular(40),
          ),
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(
              top: 30.0,
              bottom: 30.0,
              left: 30.0,
              right: 30.0,
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [

                /// Details
                pw.Expanded(
                  flex: 50,
                  child: pw.Container(
                    // color: Colors.red,
                    child: pw.Column(
                      mainAxisAlignment: pw.MainAxisAlignment.center,
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          "Organization Name",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "Meter Number",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "Recharge Amount",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "Customer Name",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(
                              REBPrepaidReceiptHeaderTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                pw.Expanded(
                  flex: 50,
                  child: pw.Container(
                    // color: Colors.blue,
                    child: pw.Column(
                      mainAxisAlignment: pw.MainAxisAlignment.center,
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          model.organizationName!,
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          model.meterNumber!,
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "BDT ${model.rechargeAmount!}",
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          model.customerName!,
                          style: pw.TextStyle(
                            fontSize: 40,
                            color: PdfColor.fromInt(SubTextColor.toARGB32()),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        /// Electricity Cost Breakdown
        pw.SizedBox(height: 70),
        pw.Column(
          children: [
            pw.Container(
              padding: pw.EdgeInsets.only(left: 10),
              alignment: pw.Alignment(-1, 0),
              child: pw.Text(
                "Electricity Cost Breakdown",
                textAlign: pw.TextAlign.left,
                style: pw.TextStyle(
                  fontSize: 70,
                  color: PdfColor.fromInt(COLOR_INPUT_TEXT.toARGB32()),
                ),
              ),
            ),
            pw.SizedBox(height: 30),
            pw.Container(
              height: 2,
              color: PdfColor.fromInt(SubTextColor.toARGB32()),
            ),
          ],
        ),
        pw.SizedBox(height: 40),
        pw.Container(
          width: (SizeConfig.screenWidth! * 5),
          decoration: pw.BoxDecoration(
            color: PdfColor.fromInt(COLOR_INPUT_TEXT_BACKGROUND.toARGB32()),
            border: pw.Border.all(
              width: 1,
              color: PdfColor.fromInt(TextFieldBorderColor.toARGB32()),
            ),
            borderRadius: pw.BorderRadius.circular(40),
          ),
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(
              top: 30.0,
              bottom: 30.0,
              left: 30.0,
              right: 30.0,
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [

                /// Details
                pw.Expanded(
                  flex: 50,
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        "Vending Amount",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Energy Cost",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Total Charge",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Demand Charge",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Meter Rent 1P",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "VAT",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Rebate",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                pw.Expanded(
                  flex: 50,
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        model.vendingAmount!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.energyCost!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.totalCharge!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.demandCharge!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.meterRent!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.vat!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.rebate!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        /// Payment Details
        pw.SizedBox(height: 70),
        pw.Column(
          children: [
            pw.Container(
              padding: pw.EdgeInsets.only(left: 10),
              alignment: pw.Alignment(-1, 0),
              child: pw.Text(
                "Payment Information",
                textAlign: pw.TextAlign.left,
                style: pw.TextStyle(
                  fontSize: 70,
                  color: PdfColor.fromInt(COLOR_INPUT_TEXT.toARGB32()),
                ),
              ),
            ),
            pw.SizedBox(height: 30),
            pw.Container(
              height: 2,
              color: PdfColor.fromInt(SubTextColor.toARGB32()),
            ),
          ],
        ),
        pw.SizedBox(height: 40),
        pw.Container(
          width: (SizeConfig.screenWidth! * 5),
          decoration: pw.BoxDecoration(
            color: PdfColor.fromInt(COLOR_INPUT_TEXT_BACKGROUND.toARGB32()),
            border: pw.Border.all(
              width: 1,
              color: PdfColor.fromInt(TextFieldBorderColor.toARGB32()),
            ),
            borderRadius: pw.BorderRadius.circular(40),
          ),
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(
              top: 30.0,
              bottom: 30.0,
              left: 30.0,
              right: 30.0,
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [

                /// Details
                pw.Expanded(
                  flex: 50,
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        "Bill Amount",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Service Charge",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Total Paid Amount",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Payment Date",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "tap Account",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Transaction ID",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Token Number",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                      tokenContainsComma
                          ? pw.SizedBox(height: 60)
                          : pw.SizedBox(height: 8),
                      pw.Text(
                        "Sequence Number",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(
                            REBPrepaidReceiptHeaderTextColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                pw.Expanded(
                  flex: 50,
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        "BDT ${model.billAmount!}",
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.serviceCharge!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.totalPaidAmount!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.paymentDate!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.tapAccountNumber!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.transactionId!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.token!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        model.sequenceNumber!,
                        style: pw.TextStyle(
                          fontSize: 40,
                          color: PdfColor.fromInt(SubTextColor.toARGB32()),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// Capitalize the first character of every word of a string
extension StringExtension on String {
  String capitalizeFirstLetter() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}

Future<String?> getReadyVersion() async {
  final sharedPreferences = await SharedPreferences.getInstance();
  return sharedPreferences.containsKey(AppConstants.READY_VERSION)
      ? sharedPreferences.getString(AppConstants.READY_VERSION)
      : '';
}

Future<bool> setReadyVersion(String versionNumber) async {
  final sharedPreferences = await SharedPreferences.getInstance();
  return await sharedPreferences.setString(
    AppConstants.READY_VERSION,
    versionNumber,
  );
}

Future<bool> clearToken() async {
  final sharedPreferences = await SharedPreferences.getInstance();
  return await sharedPreferences.remove(AppConstants.TOKEN);
}

Future<DeviceInfo> getDeviceInfo() async {
  final deviceInfo = DeviceInfo();
  final packageInfo = await PackageInfo.fromPlatform();
  final deviceInfoPlugin = DeviceInfoPlugin();

  deviceInfo.appVersionName =
  "${packageInfo.version}, Build ${packageInfo.buildNumber}";
  deviceInfo.deviceId = await DeviceIdentifierService.getId();
  deviceInfo.rootDevice = (await SecurityUtils.isRooted()) ? 1 : 0;
  deviceInfo.firebaseDeviceToken = await FirebaseMessaging.instance.getToken();

  if (Platform.isAndroid) {
    final androidInfo = await deviceInfoPlugin.androidInfo;

    deviceInfo.deviceInfoSignature = androidInfo.fingerprint;
    deviceInfo.osFirmWireBuild = androidInfo.display;
    deviceInfo.osVersion =
    '${androidInfo.version.release} (Sdk ${androidInfo.version.sdkInt})';
    deviceInfo.osName = 'android';

    deviceInfo.manufacturer = androidInfo.manufacturer;
    deviceInfo.modelName =
    '${androidInfo.brand} ${androidInfo.name} ${androidInfo.model}';
  } else if (Platform.isIOS) {
    final iosInfo = await deviceInfoPlugin.iosInfo;

    deviceInfo.deviceInfoSignature = iosInfo.identifierForVendor;
    deviceInfo.osFirmWireBuild = iosInfo.utsname.version;
    deviceInfo.osVersion = iosInfo.systemVersion;
    deviceInfo.osName = 'iOS';

    deviceInfo.manufacturer = "apple";
    deviceInfo.modelName = iosInfo.model;
  }
  return deviceInfo;
}

/// The disclosure pop-up is disabled: asks for the permission directly.
///
/// To show it again, also restore the `Get.back()` the callers used to close it.
Future<void> getCameraDisclosure({
  Function? onAccept,
  Function? onDecline,
}) async {
  try {
    await onAccept?.call();
  } on PlatformException {
    // e.g. another permission request is still running.
    onDecline?.call();
    showSnackBar(
      message: "error_requesting_permission".tr,
      type: SnackbarType.Failed.index,
      position: SnackPosition.TOP,
    );
  }
  // Get.dialog(
  //   PopScope(
  //     onPopInvokedWithResult: (didPop, result) =>
  //         () async {
  //       if (didPop) {
  //         return;
  //       }
  //     },
  //     child: AppDialog(
  //       isDismissible: false,
  //       child: (Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Text(
  //             "TAP uses your device's camera for two purposes:",
  //             style: const TextStyle(fontWeight: FontWeight.bold),
  //           ),
  //           SpaceVerticalSmall(),
  //           Text(
  //             "1. Scanning QR codes:",
  //             style: const TextStyle(fontWeight: FontWeight.bold),
  //           ),
  //           Text(
  //             "TAP uses the camera to scan QR codes for smooth operation. No images are stored or transmitted.",
  //           ),
  //           SpaceVerticalSmall(),
  //           Text(
  //             "2. NID verification:",
  //             style: const TextStyle(fontWeight: FontWeight.bold),
  //           ),
  //           Text(
  //             "The camera captures NID or selfie images for user identity verification, ensuring security. Your privacy is protected, and images are not shared with any third parties.",
  //           ),
  //           SpaceVerticalSmall(),
  //           Text(
  //             "We do not collect, transmits, share images or use the camera for any other purposes. Please grant camera permission to proceed.",
  //             // textAlign: TextAlign.left,
  //             // style: const TextStyle(fontWeight: FontWeight.bold),
  //           ),
  //           MyCheckBox(
  //             listTileCheckBox: false,
  //             onAccept: onAccept,
  //             onDecline: onDecline,
  //           ),
  //         ],
  //       )),
  //     ),
  //   ),
  //   barrierDismissible: false,
  // );
}

/// Launch URL
void launchURL({required Uri url}) async =>
    await canLaunchUrl(url)
        ? await launchUrl(url)
        : throw 'Could not launch $url';

class MyCheckBox extends StatefulWidget {
  MyCheckBox({super.key, this.listTileCheckBox, this.onAccept, this.onDecline});

  //To access this variable we use widget. in state class below
  bool? listTileCheckBox;
  Function? onAccept;
  Function? onDecline;

  @override
  State<MyCheckBox> createState() => _MyCheckBoxState();
}

class _MyCheckBoxState extends State<MyCheckBox> {
  bool isTermsChecked = false;

  @override
  Widget build(BuildContext context) {
    if (widget.onDecline == null) {
      widget.onDecline = () {
        // Get.close(2);
        Get.back();
      };
    }
    return Align(
      //Use Align so that our Container does not get all width as it happens in ListView
      alignment: Alignment.centerLeft,
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Checkbox(
                checkColor: Colors.white,
                value: widget.listTileCheckBox,
                onChanged: (val) {
                  setState(() => widget.listTileCheckBox = val);
                },
              ),
              SpaceVerticalSmall(),
              Flexible(
                child: Text(
                  "By Continuing you agree to our Privacy Policy and Terms of service.",
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton(
                onPressed: () {
                  // Get.close(widget.onDecline);
                  widget.onDecline!();
                },
                style: ButtonStyle(
                  padding: WidgetStateProperty.all(
                    EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  ),
                  backgroundColor: WidgetStateColor.resolveWith(
                        (states) => RadiusColor,
                  ),
                  shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(borderRadius: BorderRadiusSmall),
                  ),
                ),
                child: Text(
                  "Decline",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL),
                ),
              ),
              SpaceHorizontalSmall(),
              ElevatedButton(
                onPressed: widget.listTileCheckBox!
                    ? () {
                  widget.onAccept!();
                }
                    : null,
                style: ButtonStyle(
                  padding: WidgetStateProperty.all(
                    EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  ),
                  backgroundColor: WidgetStateColor.resolveWith(
                        (states) => PrimaryColor,
                  ),
                  shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(borderRadius: BorderRadiusSmall),
                  ),
                ),
                child: Text(
                  "Accept",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Function to get message from api response.
///
/// It will check if the response body has a
/// key value or it will return default error message.
String getResponseMessage(Response response, {
  List<String> keys = const ['message', 'responseMessage', 'error'],
}) {
  String message = 'something_went_wrong'.tr;
  dynamic body = response.body;

  if (body is String) {
    try {
      body = jsonDecode(body);
    } on FormatException {
      return message;
    }
  }

  if (body is Map) {
    for (var key in keys) {
      final value = body[key];
      if (value is String && value.isNotEmpty) {
        message = value;
      }
    }
  }

  return message;
}

/// Get Response message from 3rd party service.
///
/// {
///   "response": {
///     "responseCode": "101",
///     "responseType": "ERROR",
///     "responseMessage": "Internal processing error, Unable to process at this moment. Please try after sometime."
///   }
/// }
String getResponseMessageFrom3rdParty(Response response, {
  List<String> keys = const ['message', 'error'],
}) {
  String message = 'something_went_wrong'.tr;

  return response.body?['response']?['responseMessage'] ?? message;
}

bool isNullEmptyOrFalse(dynamic o) => o == null || false == o || "" == o;

/// Extension on Object to check
extension ObjectExtension on Object? {
  /// If the object is Null / Empty
  bool isNullOrEmpty() {
    if (this == null) return true;
    if (this is String && (this as String).isEmpty) return true;
    return false;
  }

  /// If the object is Null / Empty / False
  bool isNullEmptyOrFalse() {
    if (this == null) return true;
    if (this is String && (this as String).isEmpty) return true;
    if (this is bool && !(this as bool)) return true;
    return false;
  }

  /// If the object is Null / Empty / Zero / False
  bool isNullEmptyZeroOrFalse() {
    if (this == null) return true;
    if (this is String && (this as String).isEmpty) return true;
    if (this is bool && !(this as bool)) return true;
    if (this is num && (this as num) == 0) return true;
    return false;
  }
}

/// Extension on Object to check
extension StringExtensions on String? {
  /// If the string is Null / Empty
  bool isNullOrEmpty() {
    if (this == null) return true;
    if (this is String && (this as String).isEmpty) return true;
    return false;
  }
}

/// Converts a regex pattern string to a Flutter RegExp object.
// RegExp convertToFlutterRegExp(String pattern) {
//   return RegExp(pattern);
// }

RegExp convertToFlutterRegExp(String pattern) {
  return RegExp(pattern);
}

/// Method to extract min/max length and character pattern from regex
Map<String, dynamic> parsePattern(String pattern) {
  final lengthMatch = RegExp(r'\{(\d+),(\d+)\}').firstMatch(pattern);
  final minLength = lengthMatch != null ? int.parse(lengthMatch.group(1)!) : 1;
  final maxLength = lengthMatch != null
      ? int.parse(lengthMatch.group(2)!)
      : 100;

  // Remove length constraint and anchors (^ / $) from pattern for character filtering.
  // FilteringTextInputFormatter.allow uses allMatches on the full input string,
  // so anchored patterns like ^\d$ would reject any input longer than 1 character.
  // We only want the character-class portion (e.g. ^\d{1,12}$ → \d).
  final charPattern = pattern
      .replaceAll(RegExp(r'\{\d+,\d+\}'), '')
      .replaceAll(RegExp(r'^\^'), '')
      .replaceAll(RegExp(r'\$$'), '');

  return {
    'minLength': minLength,
    'maxLength': maxLength,
    'charPattern': charPattern,
  };
}

/// Name Regex Pattern.
///
/// It will allow word, letters, spaces, Period(.)
///
/// Ex: Mr. John Doe
String nameRegexPattern = r'^[a-zA-Z .]+$';

/// Function to convert an enum value to string.
///
/// Ex: FIELD_TYPES.text will return 'text'.
String enumToString<T>({required T value}) {
  String result = value.toString();
  if (result.isNotEmpty) {
    return value
        .toString()
        .split('.')
        .last;
  } else {
    return '';
  }
}

/// Method to shift the cursor to the left of the text controller.
///
/// @param textController The [TextEditingController] to shift the cursor in.
void shiftCursorToLeft(TextEditingController textController) {
  textController.selection = TextSelection.fromPosition(
    TextPosition(offset: textController.text.length),
  );
}

import 'dart:io';

import 'package:agentapp/util/image_constants.dart';
import 'package:flutter/services.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'colors_utils.dart';

generateReceiptPdf(pw.Widget content) async {
  final pdf = pw.Document();
  var assetImage = pw.MemoryImage(
    (await rootBundle.load(ImageConstants.FOOTER_PDF_PNG)).buffer.asUint8List(),
  );
  pdf.addPage(pw.Page(
      margin: pw.EdgeInsets.all(0),
      pageFormat: PdfPageFormat(1800, 2800),
      build: (pw.Context context) {
        return pw.LayoutBuilder(
            builder: (lcontext, pw.BoxConstraints lconstraints) => pw.Container(
                    child: pw.Stack(
                  children: [
                    pw.Positioned.fill(
                        child: pw.Image(assetImage,
                            alignment: pw.Alignment(-1, -1),
                            width: lconstraints.maxWidth * .80,
                            fit: pw.BoxFit.fitWidth)),
                    pw.Container(
                        child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Container(
                          height: 100,
                          color: PdfColor.fromHex(
                              '#${BtnDisableColor.value.toRadixString(16)}'),
                        ),
                        pw.Container(
                          height: 10,
                          color: PdfColor.fromHex(
                              '#${Green500.value.toRadixString(16)}'),
                        ),
                        pw.Expanded(
                            child: pw.Container(
                                padding: pw.EdgeInsets.all(57), child: content))
                      ],
                    ))
                  ],
                ))); // Center
      })); // Page
  var dir = await getTemporaryDirectory();
  final file = File("${dir.path}/example.pdf");
  await file.writeAsBytes(await pdf.save());
  OpenFile.open("${dir.path}/example.pdf");
}

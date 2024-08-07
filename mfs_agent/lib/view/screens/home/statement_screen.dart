import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:ui';

import 'package:agentapp/controller/statement_controller.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/system_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/receipt_details/billing_data_model.dart';
import 'package:agentapp/models/receipt_details/receipt_details_response_data_model.dart';
import 'package:agentapp/models/statement_model.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/card.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:agentapp/view/commonComponents/svg_icon.dart';
import 'package:agentapp/view/screens/home/receipt_config_data_model.dart';
import 'package:agentapp/view/screens/home/receipt_details_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gallery_saver/gallery_saver.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:provider/provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
// import 'package:screenshot/screenshot.dart';

class StatementPage extends StatelessWidget {
  StatementPage({Key key}) : super(key: key);
  List<StatementModel> statements = [];
  List<ReceiptConfigDataModel> receiptConfigList = [];
  bool isLoading = false;
  final GlobalKey globalKey = GlobalKey();
  GlobalKey _globalKey = GlobalKey();
  ScreenshotController screenshotController = ScreenshotController();

  bool isSameDate(DateTime other) {
    var currentDate = DateTime.now();
    return currentDate.year == other.year &&
        currentDate.month == other.month &&
        currentDate.day == other.day;
  }

  void getProcessingDialog({String message = "processing"}) {
    Get.dialog(
        WillPopScope(
          onWillPop: () {},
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
                        border: Border.all(width: 4, color: PrimaryColor)),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  SpaceVerticalMedium(),
                  Text("${'$message'.tr}"),
                  SpaceVerticalMedium(),
                ],
              )),
            ),
          ),
        ),
        barrierDismissible: false);
  }

  void getErrorDialog(StatementController controller, String errorText) {
    Get.dialog(
        WillPopScope(
          onWillPop: () {
            Get.back();
            controller.update();
          },
          child: AppDialog(
            isDismissible: false,
            padding: EdgeInsets.only(top: 10),
            child: Container(
              child: Container(
                constraints: BoxConstraints(
                  minHeight: 100,
                  minWidth: double.infinity,
                ),
                child: Container(
                    // color: Colors.red,
                    child: Column(
                  children: [
                    Container(
                        // color: Colors.pink,
                        child: SvgPicture.asset(
                      ImageConstants.TRNS_ALERT,
                      height: 125,
                      fit: BoxFit.fitHeight,
                    )),
                    SpaceVerticalMedium(),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        errorText,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SpaceVerticalMedium(),
                    GestureDetector(
                      onTap: () {
                        Get.back();
                        resetThisPage(controller);
                        // controller.update();
                      },
                      child: CardWrap(
                        cardWidth: double.maxFinite,
                        cardHeight: 51,
                        color: ErrorColor,
                        child: Container(
                          child: Center(
                              child: Text(
                            "please_try_again".tr,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: Dimensions.FONT_SIZE_LARGE,
                                color: BtnTextColor),
                          )),
                        ),
                      ),
                    )
                  ],
                )),
              ),
            ),
          ),
        ),
        barrierDismissible: false);
  }

  void resetThisPage(StatementController controller) {
    controller.isLoading = false;
    controller.ErrorMessage = '';
  }

  /// This method is used to check if transaction type is
  /// implemented on config data from server
  bool checkReceiptConfigData({String transactionType}) {
    for (var i = 0; i < receiptConfigList.length; i++) {
      if (receiptConfigList[i].code == transactionType) {
        return true;
      }
    }
    return false;
  }

  /// Determine what should do on PDF Button pressed in Statement Widget
  /// Here we are checking if statement transactionType is equal to our
  /// enum 'statementPDFType' and we are converting enum to string to compare it
  void onPDFDownloadButtonPressed(BuildContext context,
      {StatementModel item, StatementController controller}) {
    if (item.transactionType == "BPDB Prepaid" ||
        item.transactionType == "BPDBPR") {
      controller.BPDBPRReceipt(that: this, trxId: item.txCode);
    } else if (item.transactionType == "Palli Bidyut Prepaid") {
      controller.REBPrepaidReceipt(that: this, trxId: item.txCode);
    } else if (item.transactionType == "Palli Bidyut Postpaid") {
      controller.REBPostpaidReceipt(that: this, trxId: item.txCode);
    } else if (item.transactionType == "DPDC Postpaid") {
      controller.DPDCPostpaidReceipt(that: this, trxId: item.txCode);
    } else if (item.transactionType == "DPDC Prepaid") {
      controller.DPDCPrepaidReceipt(that: this, trxId: item.txCode);
    } else if (item.transactionType == "Bill Pay") {
      controller.ReceiptDetails(context, globalKey,
          that: this, trxId: item.txCode);
    }
  }

  /// Widget to get PDF Download button for statement screen
  Widget getPDFDownloadButton(BuildContext context,
      {StatementModel item, StatementController controller}) {
    /// Check if the transactionType is in implementedPDFStatement
    /// is so then there will be the PDF Download button
    if (implementedPDFStatement.contains(item.transactionType)) {
      return SizedBox(
        child: IconButton(
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(),
            icon: SvgIcon(
              iconpath: ImageConstants.pdf_download,
              color: PrimaryColor,
              height: 30,
            ),
            onPressed: () {
              onPDFDownloadButtonPressed(context,
                  item: item, controller: controller);
            }),
      );
    } else if (checkReceiptConfigData(transactionType: item.transactionType)) {
      return SizedBox(
        child: IconButton(
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(),
            icon: SvgIcon(
              iconpath: ImageConstants.pdf_download,
              color: PrimaryColor,
              height: 30,
            ),
            onPressed: () {
              controller.StatementReceipt(
                  that: this, code: item.transactionType, txCode: item.txCode);
            }),
      );
    } else {
      return SizedBox.shrink();
    }
  }

  Widget ListTile(StatementModel item, StatementController controller,
      BuildContext context) {
    DateTime dateData = DateTime.parse(item.transactionDate);
    String dateText = '';
    String timeText = DateFormat.jm().format(dateData);
    if (isSameDate(dateData)) {
      dateText = 'today'.tr;
    } else {
      dateText = DateFormat('dd/MM/yyyy').format(dateData);
    }
    String userName = '';
    if (item.actionType == 'DEBIT')
      userName = item.receiverName +
          (item.receiverNumber != null ? ' (${item.receiverNumber})' : '');
    else
      userName = item.senderName != null
          ? item.senderName
          : '' + (item.senderNumber != null ? ' (${item.senderNumber})' : '');
    return GestureDetector(
      onTap: () {
        Clipboard.setData(ClipboardData(text: item.txCode));
        showSnackBar(
            message: 'transaction_number_copied'.tr,
            type: SnackbarType.Information.index);
      },
      child: Container(
        // padding: EdgeInsets.symmetric(vertical: 13),
        padding: EdgeInsets.only(
            left: AppLeftPadding, right: AppRightPadding, top: 13, bottom: 13),
        decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: RadiusColor))),

        child: Row(
          // mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                  color: item.actionType == 'CREDIT' ? Green100 : GridColor4,
                  borderRadius: BorderRadius.circular(100)),
              child: Center(
                child: SvgPicture.asset(
                  item.actionType == 'CREDIT'
                      ? ImageConstants.ARROW_RIGHT_GREEN
                      : ImageConstants.ARROW_LEFT_RED,
                  fit: BoxFit.contain,
                  // height: 30,
                  // width: 30,
                ),
              ),
            ),
            SpaceHorizontalSmall(),
            SpaceHorizontalSmall(),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.transactionType,
                    style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                  ),
                  Text(
                    userName,
                    style: TextStyle(
                        fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL + 1,
                        color: SubTextColor),
                  ),
                  Text(
                    'Txn No: ' + item.txCode,
                    style: TextStyle(
                        fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL + 1,
                        color: SubTextColor),
                  ),
                ],
              ),
            ),
            getPDFDownloadButton(context, item: item, controller: controller),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '৳${item.amount.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                    color:
                        item.actionType == 'CREDIT' ? PrimaryColor : ErrorColor,
                  ),
                ),
                Text(
                  '${dateText}',
                  style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                      color: SubTextColor),
                  textAlign: TextAlign.end,
                ),
                Text(
                  '${timeText}',
                  style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                      color: SubTextColor),
                  textAlign: TextAlign.end,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: GetBuilder<StatementController>(initState: (_) async {
      StatementController controller = Get.find<StatementController>();
      isLoading = true;
      Response response = await controller.getStatement();
      if (response.statusCode == 200) {
        statements = List<StatementModel>.from(response.body['statement']
            .map(((item) => new StatementModel.fromJson(item))));

        // Get Receipt Config Data Model
        Response receiptResponse = await controller.getReceiptConfigData();
        if (receiptResponse.statusCode == 200) {
          receiptConfigList = List<ReceiptConfigDataModel>.from(receiptResponse
              .body
              .map(((item) => ReceiptConfigDataModel.fromJson(item))));
        }
      }
      isLoading = false;
      controller.update();
    }, builder: (controller) {
      return Scaffold(
        appBar: CustomAppBar(
          title: 'statement'.tr,
          showLeadingIcon: false,
          actionButtons: [],
        ),
        body: ReceiptDetailsScreen(),

        //       SingleChildScrollView(
        //         child: Column(
        //           children: [
        //             ElevatedButton(
        //               onPressed: () async {
        //                 // final directory = (await getApplicationDocumentsDirectory())
        //                 //     .path; //from path_provide package

        //                 // final directory = (await getExternalStorageDirectories(
        //                 //     type: StorageDirectory
        //                 //         .pictures)); //from path_provide package
        //                 // String fileName =
        //                 //     DateTime.now().microsecondsSinceEpoch.toString();
        //                 // // String path = '${directory}';
        //                 // String path = '${directory[0].path}';

        //                 // screenshotController.captureAndSave(
        //                 //     path, //set path where screenshot will be saved
        //                 //     fileName: fileName);

        //                 await screenshotController
        //                     .capture(
        //                         pixelRatio: 3.0,
        //                         delay: const Duration(milliseconds: 10))
        //                     .then((Uint8List image) async {
        //                   if (image != null) {
        //                     // final directory =
        //                     //     await getApplicationDocumentsDirectory();
        //                     String fileName =
        //                         DateTime.now().microsecondsSinceEpoch.toString();
        //                     // final imagePath =
        //                     //     await File('${directory.path}/$fileName').create();
        //                     // await imagePath.writeAsBytes(image);

        //                     // screenshotController.captureAndSave(imagePath.path,
        //                     //     fileName: fileName);

        //                     /// Share Plugin
        //                     // await Share.shareXFiles([XFile(imagePath.path)]);

        //                     final directory =
        //                         await getApplicationDocumentsDirectory();
        //                     final imagePath =
        //                         '${directory.path}/${DateTime.now().millisecond}.png';
        //                     final imageFile = File(imagePath);
        //                     await imageFile.writeAsBytes(image);

        //                     await GallerySaver.saveImage(imageFile.path)
        //                         .then((bool success) async {
        //                       OpenFilex.open(imageFile.path);
        //                       // await Share.shareXFiles([XFile(imageFile.path)]);
        //                       ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        //                         content:
        //                             Text('Image saved to gallery successfully!'),
        //                       ));
        //                     });
        //                   }
        //                 });

        //                 // final image = await screenshotController.capture();
        //                 // if (image != null) {
        //                 //   String fileName =
        //                 //       DateTime.now().microsecondsSinceEpoch.toString();
        //                 //   final directory = await getApplicationDocumentsDirectory();
        //                 //   final imagePath = '${directory.path}/$fileName';
        //                 //   final imageFile = File(imagePath);
        //                 //   await imageFile.writeAsBytes(image);

        //                 //   // screenshotController.captureAndSave(imagePath,
        //                 //   //     fileName: fileName);

        //                 //   await GallerySaver.saveImage(imageFile.path)
        //                 //       .then((bool success) {
        //                 //     ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        //                 //       content: Text('Image saved to gallery successfully!'),
        //                 //     ));
        //                 //   });

        //                 //   showDialog(
        //                 //     useSafeArea: false,
        //                 //     context: context,
        //                 //     builder: (context) => Scaffold(
        //                 //       appBar: AppBar(
        //                 //         title: Text("Captured widget screenshot"),
        //                 //       ),
        //                 //       body: Center(child: Image.memory(image)),
        //                 //     ),
        //                 //   );
        //                 // }
        //               },
        //               child: Text('Capture Image'),
        //             ),
        //             Screenshot(
        //               controller: screenshotController,
        //               child: BillingInfoWidget(),
        //             ),
        //           ],
        //         ),
        //       ),
        //     );
        //   },
        // )

        // isLoading
        //     ? Container(
        //         child: Center(
        //           child: CircularProgressIndicator(),
        //         ),
        //       )
        //     : SingleChildScrollView(
        //         child: Column(
        //             mainAxisAlignment: MainAxisAlignment.start,
        //             crossAxisAlignment: CrossAxisAlignment.start,
        //             children: [
        //             ...statements
        //                 .map((item) => ListTile(item, controller, context))
        //           ])),

        //   Column(
        //   children: [
        //     RepaintBoundary(
        //       key: _globalKey,
        //       // controller: controller.screenshotController,
        //       child: BillingInfoWidget(),
        //       // Column(
        //       //     mainAxisAlignment: MainAxisAlignment.start,
        //       //     crossAxisAlignment: CrossAxisAlignment.start,
        //       //     children: [
        //       //       ...statements
        //       //           .map((item) => ListTile(item, controller, context))
        //       //     ]),
        //     ),
        //     SizedBox(height: 20),
        //     ElevatedButton(
        //       onPressed: () async {
        //         try {
        //           await _generateImage(context);
        //           ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        //             content: Text('Image generated successfully!'),
        //           ));
        //         } catch (e) {
        //           ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        //             content: Text('Failed to generate image: $e'),
        //           ));
        //         }
        //       },
        //       child: Text('Generate Image'),
        //     ),
        //   ],
        // )
        // );
      );
    }));
  }

  Future<void> _generateImage(BuildContext context) async {
    try {
      //extract bytes
      final RenderRepaintBoundary boundary =
          _globalKey.currentContext.findRenderObject();
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      final Uint8List pngBytes = byteData.buffer.asUint8List();

      //create file
      final String dir = (await getApplicationDocumentsDirectory()).path;
      final String fullPath = '$dir/${DateTime.now().millisecond}.png';
      File capturedFile = File(fullPath);
      await capturedFile.writeAsBytes(pngBytes);
      print(capturedFile.path);

      await GallerySaver.saveImage(capturedFile.path).then((value) {
        print(value);
      });
    } catch (e) {
      print(e);
    }

    // RenderRepaintBoundary boundary =
    //     _globalKey.currentContext.findRenderObject() as RenderRepaintBoundary;
    // ui.Image image = await boundary.toImage(pixelRatio: 3.0);
    // ByteData byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    // Uint8List pngBytes = byteData.buffer.asUint8List();

    // // You can now save the image as a file or do whatever you need with the image data
    // // For example, saving to a file:
    // final String dir = (await getApplicationDocumentsDirectory()).path;
    // final String fullPath = '$dir/screenshot.png';
    // File file = File(fullPath);
    // await file.writeAsBytes(pngBytes);

    // return showDialog(
    //   useSafeArea: false,
    //   context: context,
    //   builder: (context) => Scaffold(
    //     appBar: AppBar(
    //       title: Text("Captured widget screenshot"),
    //     ),
    //     body: Center(child: Image.memory(pngBytes)),
    //   ),
    // );
  }
}

class BillingInfoWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    List<BillingDataModel> billingData = [];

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

    ReceiptDetailsResponseDataModel responseDataModel =
        ReceiptDetailsResponseDataModel.fromJson(demoResponse);

    billingData = responseDataModel.billingData;
    Image tapLogo = Image.asset(ImageConstants.TAP_LOGO, fit: BoxFit.contain);

    return LayoutBuilder(
        builder: (BuildContext lcontext, BoxConstraints lconstraints) =>
            Container(
              color: Colors.white,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    alignment: Alignment.center,
                    height: 400,
                    padding: EdgeInsets.only(
                        top: 20, left: 60, bottom: 20, right: 60),
                    color: Color(REBPrepaidReceiptHeaderColor),
                    child: Row(
                      children: [
                        /// TAP Logo
                        Image.asset(
                          ImageConstants.TAP_LOGO,
                          fit: BoxFit.contain,
                          alignment: Alignment.center,
                          width: lconstraints.maxWidth * .12,
                        ),

                        /// Green bar
                        Padding(
                          padding: EdgeInsets.only(
                              left: 80, top: 50, bottom: 50, right: 80),
                          child: Container(
                            width: 5,
                            color: Green500,
                          ),
                        ),

                        /// Service Logo
                        Image.asset(
                          ImageConstants.TAP_LOGO,
                          fit: BoxFit.contain,
                          alignment: Alignment.center,
                          width: lconstraints.maxWidth * .12,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    alignment: Alignment.center,
                    // color: PdfColors.blue,
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text("Money Receipt",
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 100,
                                color: Color(REBPrepaidReceiptHeaderTextColor),
                              )),
                        ]),
                  ),
                ],
              ),
            ));

    // return Column(
    //   children: billingData.map((billingData) {
    //     return Column(
    //       crossAxisAlignment: CrossAxisAlignment.start,
    //       children: [
    //         Text(
    //           billingData.title,
    //           style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    //         ),
    //         ...billingData.billDetails.map((detail) {
    //           return Row(
    //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //             children: [
    //               Text(detail.label),
    //               Text(detail.value),
    //             ],
    //           );
    //         }).toList(),
    //         SizedBox(height: 10),
    //       ],
    //     );
    //   }).toList(),
    // );

    // return LayoutBuilder(
    //   builder: (lcontext, BoxConstraints lconstraints) => Container(
    //       color: Colors.white,
    //       child: Container(
    //           child: Column(
    //         children: [
    //           Container(
    //               child: Column(
    //             mainAxisAlignment: MainAxisAlignment.start,
    //             crossAxisAlignment: CrossAxisAlignment.start,
    //             children: [
    //               Container(
    //                 alignment: Alignment.center,
    //                 height: 400,
    //                 padding: EdgeInsets.only(
    //                     top: 20, left: 60, bottom: 20, right: 60),
    //                 color: Color(REBPrepaidReceiptHeaderColor),
    //                 child: Row(children: [
    //                   Expanded(
    //                     flex: 40,
    //                     child: Container(
    //                       alignment: Alignment.center,
    //                       // color: PdfColors.red,
    //                       child: Row(children: [
    //                         /// TAP Logo
    //                         Image.asset(
    //                           ImageConstants.TAP_LOGO,
    //                           fit: BoxFit.contain,
    //                           alignment: Alignment.center,
    //                           width: lconstraints.maxWidth * .12,
    //                         ),

    //                         /// Green bar
    //                         Padding(
    //                           padding: EdgeInsets.only(
    //                               left: 80, top: 50, bottom: 50, right: 80),
    //                           child: Container(
    //                             width: 5,
    //                             color: Color(REBPrepaidReceiptHeaderTextColor),
    //                           ),
    //                         ),

    //                         /// Service Logo
    //                         Image.asset(
    //                           ImageConstants.TAP_LOGO,
    //                           fit: BoxFit.contain,
    //                         ),
    //                       ]),
    //                     ),
    //                   ),
    //                   Expanded(
    //                     flex: 60,
    //                     child: Container(
    //                       alignment: Alignment.center,
    //                       // color: PdfColors.blue,
    //                       child: Row(
    //                           mainAxisAlignment: MainAxisAlignment.end,
    //                           crossAxisAlignment: CrossAxisAlignment.end,
    //                           children: [
    //                             Text("Money Receipt",
    //                                 textAlign: TextAlign.right,
    //                                 style: TextStyle(
    //                                   fontSize: 100,
    //                                   color: Color(
    //                                       REBPrepaidReceiptHeaderTextColor),
    //                                 )),
    //                           ]),
    //                     ),
    //                   ),
    //                 ]),
    //               ),
    //               Container(
    //                 height: 15,
    //                 color: Color(PrimaryColor.value),
    //               ),
    //               Expanded(
    //                   child: Container(
    //                 padding: EdgeInsets.all(57),
    //                 child: Column(
    //                   children: billingData.map((billingData) {
    //                     return Column(
    //                       crossAxisAlignment: CrossAxisAlignment.start,
    //                       children: [
    //                         Text(
    //                           billingData.title,
    //                           style: TextStyle(
    //                               fontSize: 18, fontWeight: FontWeight.bold),
    //                         ),
    //                         ...billingData.billDetails.map((detail) {
    //                           return Row(
    //                             mainAxisAlignment:
    //                                 MainAxisAlignment.spaceBetween,
    //                             children: [
    //                               Text(detail.label),
    //                               Text(detail.value),
    //                             ],
    //                           );
    //                         }).toList(),
    //                         SizedBox(height: 10),
    //                       ],
    //                     );
    //                   }).toList(),
    //                 ),
    //               )),
    //             ],
    //           )),

    //           /// Footer Image
    //           Positioned.fill(
    //             child: Image.asset(ImageConstants.FOOTER_PDF_PNG,
    //                 alignment: Alignment(-1, -1),
    //                 width: lconstraints.maxWidth * .50,
    //                 fit: BoxFit.fitWidth),
    //           )
    //         ],
    //       ))),
    // );
  }
}

class BillingDataProvider with ChangeNotifier {
  List<BillingDataModel> billingData = [];
  bool isLoaded = false;

  BillingDataProvider() {
    _fetchData();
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

  Future<void> _fetchData() async {
    ReceiptDetailsResponseDataModel responseDataModel =
        ReceiptDetailsResponseDataModel.fromJson(demoResponse);

    billingData = responseDataModel.billingData;
    notifyListeners();
  }
}

class MoneyReceiptPage extends StatelessWidget {
  final ScreenshotController screenshotController = ScreenshotController();
  final GlobalKey _globalKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: Text('Money Receipt'),
      //   actions: [
      //     IconButton(
      //       icon: Icon(Icons.camera_alt),
      //       onPressed: () async {
      //         await captureFullScrollView(context);
      //       },
      //     ),
      //   ],
      // ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.download),
        onPressed: () => captureFullScrollView(context),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            RepaintBoundary(
              key: _globalKey,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context),
                    SpaceVerticalMedium(),
                    _buildBillingInformation(),
                    SpaceVerticalMedium(),
                    _buildPaymentInformation(),
                    SpaceVerticalMedium(),
                    Image.asset(
                      ImageConstants.FOOTER_PDF_PNG,
                      alignment: Alignment(-1, -1),
                      fit: BoxFit.fitWidth,
                      width: MediaQuery.of(context).size.width * 0.65,
                    ),
                  ],
                ),
              ),
            ),
            SpaceVerticalMedium(),
            Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 10.0, horizontal: 10.0),
              child: Row(
                children: [
                  Expanded(
                      child: FooterButton(
                    title: "Download",
                    onPress: () => captureFullScrollView(context),
                  )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      color: Color(0xffe8f3eb), // Light green background
      child: Column(
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                /// TAP Logo
                Image.asset(ImageConstants.TAP_LOGO,
                    fit: BoxFit.contain,
                    width: MediaQuery.of(context).size.width * 0.12),

                /// Vertical Line between logos
                Padding(
                  padding: const EdgeInsets.only(left: 15, right: 15),
                  child: Container(
                    width: 2,
                    height: 50,
                    color: Color(0xff186537),
                  ),
                ),

                /// Service Logo
                Image.asset(ImageConstants.TAP_LOGO,
                    fit: BoxFit.contain,
                    width: MediaQuery.of(context).size.width * 0.12),
                Spacer(),
                Text(
                  'Money Receipt',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff186537),
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 4,
            color: Color(0xff05b23e), // Deep green horizontal line
          ),
        ],
      ),
    );
  }

  Widget _buildBillingInformation() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 15),
              child: Container(
                alignment: Alignment(-1, 0),
                child: Text(
                  "Billing Information",
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 18,
                    color: COLOR_INPUT_TEXT,
                  ),
                ),
              ),
            ),
            SpaceVerticalSmall(),
            Padding(
              padding: const EdgeInsets.only(left: 15, right: 15),
              child: Container(
                height: 1,
                color: SubTextColor,
              ),
            ),
          ],
        ),
        SpaceVerticalSmall(),
        Padding(
          padding: const EdgeInsets.all(10.0),
          child: Container(
            // width: (SizeConfig.screenWidth * 5),
            decoration: BoxDecoration(
              color: COLOR_INPUT_TEXT_BACKGROUND,
              border: Border.all(
                width: 1,
                color: TextFieldBorderColor,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.only(
                  top: 15.0, bottom: 15.0, left: 15.0, right: 15.0),
              child: Column(
                children: [
                  _buildInfoRow('Organisation Name', ': DESCO Prepaid'),
                  _buildInfoRow('Meter Number', ': 030110170013'),
                  _buildInfoRow('Account Number', ': 24019790'),
                  _buildInfoRow('Total Bill Amount', ': BDT 2790'),
                  _buildInfoRow('Token No', ': 3674-7636-5153-6584-6563'),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentInformation() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 15),
              child: Container(
                alignment: Alignment(-1, 0),
                child: Text(
                  "Payment Information",
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 18,
                    color: COLOR_INPUT_TEXT,
                  ),
                ),
              ),
            ),
            SpaceVerticalSmall(),
            Padding(
              padding: const EdgeInsets.only(left: 15, right: 15),
              child: Container(
                height: 1,
                color: SubTextColor,
              ),
            ),
          ],
        ),
        SpaceVerticalSmall(),
        Padding(
          padding: const EdgeInsets.all(10.0),
          child: Container(
            // width: (SizeConfig.screenWidth * 5),
            decoration: BoxDecoration(
              color: COLOR_INPUT_TEXT_BACKGROUND,
              border: Border.all(
                width: 1,
                color: TextFieldBorderColor,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.only(
                  top: 15.0, bottom: 15.0, left: 15.0, right: 15.0),
              child: Column(
                children: [
                  _buildInfoRow('Paid Amount', ': BDT 2790'),
                  _buildInfoRow('Payment Date', ': August 04, 2024'),
                  _buildInfoRow('Tap Account', ': 01972378707'),
                  _buildInfoRow('Transaction ID', ': DESPROWWTKHLKGU'),
                  _buildInfoRow('Service Charge', ': 0'),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        // mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: TextStyle(
                color: Color(0xff186537),
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(value),
          ),
        ],
      ),
    );
  }

  Future<void> _generateDynamicImage(BuildContext context) async {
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
    }
  }

  Future<void> captureFullScrollView(BuildContext context) async {
    await Future.delayed(Duration(milliseconds: 100));
    try {
      RenderRepaintBoundary boundary = _globalKey.currentContext
          ?.findRenderObject() as RenderRepaintBoundary;
      if (boundary != null) {
        var image = await boundary.toImage(pixelRatio: 3.0);
        ByteData byteData = await image.toByteData(format: ImageByteFormat.png);
        if (byteData != null) {
          final buffer = byteData.buffer.asUint8List();
          final directory = (await getApplicationDocumentsDirectory()).path;
          final fileName = DateTime.now().millisecond.toString();
          final filePath = '$directory/Receipt $fileName.png';
          final file = File(filePath);
          await file.writeAsBytes(buffer);
          await GallerySaver.saveImage(file.path).then((value) {
            print(file.path);
            OpenFilex.open(file.path);
          });
          // ScaffoldMessenger.of(context).showSnackBar(
          //     SnackBar(content: Text('Screenshot saved to $filePath')));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to capture screenshot')));
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to capture screenshot')));
      }
    } catch (e) {
      print(e);
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error capturing screenshot: $e')));
    }
  }
}

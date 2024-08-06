import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:agentapp/controller/statement_controller.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/colors_utils.dart';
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
import 'package:agentapp/view/commonComponents/svg_icon.dart';
import 'package:agentapp/view/screens/home/receipt_config_data_model.dart';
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
        child: GetBuilder<StatementController>(
      initState: (_) async {
        StatementController controller = Get.find<StatementController>();
        isLoading = true;
        Response response = await controller.getStatement();
        if (response.statusCode == 200) {
          statements = List<StatementModel>.from(response.body['statement']
              .map(((item) => new StatementModel.fromJson(item))));

          // Get Receipt Config Data Model
          Response receiptResponse = await controller.getReceiptConfigData();
          if (receiptResponse.statusCode == 200) {
            receiptConfigList = List<ReceiptConfigDataModel>.from(
                receiptResponse.body
                    .map(((item) => ReceiptConfigDataModel.fromJson(item))));
          }
        }
        isLoading = false;
        controller.update();
      },
      builder: (controller) {
        return Scaffold(
          appBar: CustomAppBar(
            title: 'statement'.tr,
            showLeadingIcon: false,
            actionButtons: [],
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                ElevatedButton(
                  onPressed: () async {
                    // final directory = (await getApplicationDocumentsDirectory())
                    //     .path; //from path_provide package

                    // final directory = (await getExternalStorageDirectories(
                    //     type: StorageDirectory
                    //         .pictures)); //from path_provide package
                    // String fileName =
                    //     DateTime.now().microsecondsSinceEpoch.toString();
                    // // String path = '${directory}';
                    // String path = '${directory[0].path}';

                    // screenshotController.captureAndSave(
                    //     path, //set path where screenshot will be saved
                    //     fileName: fileName);

                    await screenshotController
                        .capture(
                            pixelRatio: 3.0,
                            delay: const Duration(milliseconds: 10))
                        .then((Uint8List image) async {
                      if (image != null) {
                        // final directory =
                        //     await getApplicationDocumentsDirectory();
                        String fileName =
                            DateTime.now().microsecondsSinceEpoch.toString();
                        // final imagePath =
                        //     await File('${directory.path}/$fileName').create();
                        // await imagePath.writeAsBytes(image);

                        // screenshotController.captureAndSave(imagePath.path,
                        //     fileName: fileName);

                        /// Share Plugin
                        // await Share.shareXFiles([XFile(imagePath.path)]);

                        final directory =
                            await getApplicationDocumentsDirectory();
                        final imagePath =
                            '${directory.path}/${DateTime.now().millisecond}.png';
                        final imageFile = File(imagePath);
                        await imageFile.writeAsBytes(image);

                        await GallerySaver.saveImage(imageFile.path)
                            .then((bool success) async {
                          OpenFilex.open(imageFile.path);
                          // await Share.shareXFiles([XFile(imageFile.path)]);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content:
                                Text('Image saved to gallery successfully!'),
                          ));
                        });
                      }
                    });

                    // final image = await screenshotController.capture();
                    // if (image != null) {
                    //   String fileName =
                    //       DateTime.now().microsecondsSinceEpoch.toString();
                    //   final directory = await getApplicationDocumentsDirectory();
                    //   final imagePath = '${directory.path}/$fileName';
                    //   final imageFile = File(imagePath);
                    //   await imageFile.writeAsBytes(image);

                    //   // screenshotController.captureAndSave(imagePath,
                    //   //     fileName: fileName);

                    //   await GallerySaver.saveImage(imageFile.path)
                    //       .then((bool success) {
                    //     ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    //       content: Text('Image saved to gallery successfully!'),
                    //     ));
                    //   });

                    //   showDialog(
                    //     useSafeArea: false,
                    //     context: context,
                    //     builder: (context) => Scaffold(
                    //       appBar: AppBar(
                    //         title: Text("Captured widget screenshot"),
                    //       ),
                    //       body: Center(child: Image.memory(image)),
                    //     ),
                    //   );
                    // }
                  },
                  child: Text('Capture Image'),
                ),
                Screenshot(
                  controller: screenshotController,
                  child: BillingInfoWidget(),
                ),
              ],
            ),
          ),
        );
      },
    )

        // isLoading
        //     ? Container(
        //         child: Center(
        //           child: CircularProgressIndicator(),
        //         ),
        //       )
        //     : SingleChildScrollView(
        //         child: Column(
        //         children: [
        //           RepaintBoundary(
        //             key: _globalKey,
        //             // controller: controller.screenshotController,
        //             child: BillingInfoWidget(),
        //             // Column(
        //             //     mainAxisAlignment: MainAxisAlignment.start,
        //             //     crossAxisAlignment: CrossAxisAlignment.start,
        //             //     children: [
        //             //       ...statements
        //             //           .map((item) => ListTile(item, controller, context))
        //             //     ]),
        //           ),
        //           SizedBox(height: 20),
        //           ElevatedButton(
        //             onPressed: () async {
        //               try {
        //                 await _generateImage(context);
        //                 ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        //                   content: Text('Image generated successfully!'),
        //                 ));
        //               } catch (e) {
        //                 ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        //                   content: Text('Failed to generate image: $e'),
        //                 ));
        //               }
        //             },
        //             child: Text('Generate Image'),
        //           ),
        //         ],
        //       )),
        );
    // }));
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

    return Container(
      color: Colors.white,
      child: Column(
        children: billingData.map((billingData) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                billingData.title,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              ...billingData.billDetails.map((detail) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(detail.label),
                    Text(detail.value),
                  ],
                );
              }).toList(),
              SizedBox(height: 10),
            ],
          );
        }).toList(),
      ),
    );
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

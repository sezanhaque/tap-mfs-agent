import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/receipt_details/bill_details_model.dart';
import 'package:agentapp/models/receipt_details/billing_data_model.dart';
import 'package:agentapp/models/receipt_details/receipt_details_response_data_model.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gallery_saver/gallery_saver.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';

class ReceiptDetailsScreen extends StatelessWidget {
  final ScreenshotController screenshotController = ScreenshotController();
  final GlobalKey _globalKey = GlobalKey();

  Map<String, dynamic> demoResponse = {
    "responseCode": "000",
    "responseType": "SUCCESS",
    "responseMessage": "SUCCESS",
    "billingData": [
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
      },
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
    ],
    "logo": "BNSCC.jpg"
  };
  ReceiptDetailsResponseDataModel responseDataModel;

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    responseDataModel = ReceiptDetailsResponseDataModel.fromJson(demoResponse);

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
                    _buildInformationSection(),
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
            // SpaceVerticalMedium(),
            // Padding(
            //   padding:
            //       const EdgeInsets.symmetric(vertical: 10.0, horizontal: 10.0),
            //   child: Row(
            //     children: [
            //       Expanded(
            //           child: FooterButton(
            //         title: "Download",
            //         onPress: () => captureFullScrollView(context),
            //       )),
            //     ],
            //   ),
            // ),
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

  Widget _buildInformationSection() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: responseDataModel.billingData
          .map<Widget>((BillingDataModel billingDataModel) {
        return Column(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 15),
                  child: Container(
                    alignment: Alignment(-1, 0),
                    child: Text(
                      billingDataModel.title,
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
                    children: billingDataModel.billDetails
                        .map<Widget>((BillDetailsModel billDetailsModel) {
                      return Column(
                        children: [
                          _buildInfoRow(
                              billDetailsModel.label, billDetailsModel.value),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
            SpaceVerticalMedium(),
          ],
        );
      }).toList(),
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
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(": "),
                Expanded(
                    child: Text(
                  value,
                ))
              ],
            ),
          ),
        ],
      ),
    );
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

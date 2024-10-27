import 'package:agentapp/controller/statement_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/system_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/statement_model.dart';
import 'package:agentapp/services/receipt_service.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/card.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:agentapp/view/commonComponents/custom_download_button.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/screens/home/receipt_config_data_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
// import 'package:screenshot/screenshot.dart';

class StatementPage extends StatelessWidget {
  StatementPage({Key? key}) : super(key: key);
  List<StatementModel> statements = [];
  List<ReceiptConfigDataModel> receiptConfigList = [];
  bool isLoading = false;

  bool isSameDate(DateTime other) {
    var currentDate = DateTime.now();
    return currentDate.year == other.year &&
        currentDate.month == other.month &&
        currentDate.day == other.day;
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
  bool checkReceiptConfigData({String? transactionType}) {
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
  void onPDFDownloadButtonPressed(
      {required StatementModel item, StatementController? controller}) {
    if (item.transactionType == "BPDB Prepaid" ||
        item.transactionType == "BPDBPR") {
      controller!.BPDBPRReceipt(that: this, trxId: item.txCode!);
    } else if (item.transactionType == "Palli Bidyut Prepaid") {
      controller!.REBPrepaidReceipt(that: this, trxId: item.txCode!);
    } else if (item.transactionType == "Palli Bidyut Postpaid") {
      controller!.REBPostpaidReceipt(that: this, trxId: item.txCode!);
    } else if (item.transactionType == "DPDC Postpaid") {
      controller!.DPDCPostpaidReceipt(that: this, trxId: item.txCode!);
    } else if (item.transactionType == "DPDC Prepaid") {
      controller!.DPDCPrepaidReceipt(that: this, trxId: item.txCode!);
    }
  }

  /// Widget to get PDF Download button for statement screen
  Widget getDownloadButton(
      {required StatementModel item, StatementController? controller}) {
    /// Check if the transactionType is in implementedPDFStatement
    /// is so then there will be the PDF Download button
    if (implementedPDFStatement.contains(item.transactionType)) {
      return CustomDownloadButton(
          text: 'download_receipt'.tr.toUpperCase(),
          onPressed: () {
            onPDFDownloadButtonPressed(item: item, controller: controller);
          });
    } else if (checkReceiptConfigData(transactionType: item.transactionType)) {
      return CustomDownloadButton(
          text: 'download_receipt'.tr.toUpperCase(),
          onPressed: () {
            controller?.StatementReceipt(
                that: this, code: item.transactionType, txCode: item.txCode);
          });
    }

    /// For Dynamic Receipt
    /// Check if transactionType is in Receipt Service
    else if (ReceiptService.isServiceValueImplemented(item.transactionType!)) {
      return CustomDownloadButton(
          text: 'download_receipt'.tr.toUpperCase(),
          onPressed: () {
            Get.toNamed(RouteHelper.getReceiptDetailsRoute(), arguments: [
              {"transactionId": item.txCode},
              {"transactionType": item.transactionType}
            ]);
          });
    } else {
      return SizedBox.shrink();
    }
  }

  Widget ListTile(StatementModel item, StatementController controller) {
    DateTime dateData = DateTime.parse(item.transactionDate!);
    String dateText = '';
    String timeText = DateFormat.jm().format(dateData);
    if (isSameDate(dateData)) {
      dateText = 'today'.tr;
    } else {
      dateText = DateFormat('dd/MM/yyyy').format(dateData);
    }
    String? userName = '';
    if (item.actionType == 'DEBIT')
      userName = item.receiverName! +
          (item.receiverNumber != null ? ' (${item.receiverNumber})' : '');
    else
      userName = item.senderName != null
          ? item.senderName!
          : '' + (item.senderNumber != null ? ' (${item.senderNumber})' : '');
    return GestureDetector(
      onTap: () {
        Clipboard.setData(ClipboardData(text: item.txCode ?? ""));
        showSnackBar(
            message: 'transaction_number_copied'.tr,
            type: SnackbarType.Information.index);
      },
      child: Container(
        // padding: EdgeInsets.symmetric(vertical: 13),
        padding: EdgeInsets.only(
            left: AppLeftPadding, right: AppRightPadding, top: 10, bottom: 10),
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
                    item.transactionType!,
                    style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                  ),
                  Text(
                    userName,
                    style: TextStyle(
                        fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL + 1,
                        color: SubTextColor),
                  ),
                  Text(
                    'Txn No: ' + item.txCode!,
                    style: TextStyle(
                        fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL + 1,
                        color: SubTextColor),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '৳${item.amount!.toStringAsFixed(2)}',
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
                SpaceCustoom(5.0, 0.0),
                getDownloadButton(item: item, controller: controller),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Add a temporary statement for testing purpose
  void addTempStatement() {
    StatementModel _tempStatement = new StatementModel.fromJson({
      "transactionType": "Palli Bidyut Postpaid",
      "amount": 1000.00,
      "transactionDate": "2024-03-15T12:00:00.000Z",
      "txCode": "REBOXD2E5XB9WW0",
      "senderNumber": 01711111111,
      "receiverNumber": 01711111111,
      "senderName": "Sender Name",
      "receiverName": "Receiver Name",
      "actionType": "DEBIT"
    });

    statements.insert(0, _tempStatement);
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

        // addTempStatement();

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
        body: isLoading
            ? Container(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            : SingleChildScrollView(
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    ...statements.map((item) => ListTile(item, controller))
                  ])),
      );
    }));
  }
}

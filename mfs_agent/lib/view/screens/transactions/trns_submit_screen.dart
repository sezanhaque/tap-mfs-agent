import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/trns_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/util/dimensions.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/clonedWidgets/slide_to_confirm.dart';
import 'package:mfs_agent/view/commonComponents/card.dart';
import 'package:mfs_agent/view/commonComponents/custom_app_bar.dart';
import 'package:mfs_agent/view/commonComponents/custom_dialog.dart';
import 'package:mfs_agent/view/commonComponents/info_cell.dart';
import 'package:mfs_agent/view/screens/transactions/trns_helper.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class TrnsSubmitScreen extends StatelessWidget {
  TextEditingController pinCodeController = new TextEditingController(text: "");
  Widget getTransactionSummary(controller) {
    if ((int.parse(Get.parameters['trnsType']) == TrnsType.NIDFees.index)) {
      return getNidTransactionSummary(controller);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.CashIn.index)) {
      return getCashInTransactionSummary(controller);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.Institution.index)) {
      return getInstitutionTransactionSummary(controller);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.Insurance.index)) {
      return getInsuranceTransactionSummary(controller);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DPDCPostPaid.index)) {
      return getDPDCPostPaidSummary(controller);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DESCOPrePaid.index)) {
      return getDESCOPrePaidSummary(controller);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DESCOPostPaid.index)) {
      return getDESCOPostPaidSummary(controller);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.B2BREFUND.index)) {
      return getB2bRefundSummary(controller);
    }
  }

  List<Widget> getTransactionAmountInfoCells({controller, payload = null}) {
    if ((int.parse(Get.parameters['trnsType']) == TrnsType.NIDFees.index)) {
      return getNidTransactionAmountInfoCells(controller);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.CashIn.index)) {
      return getCashInTransactionAmountInfoCells(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.Insurance.index)) {
      return getInsuranceTransactionAmountInfoCells(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DPDCPostPaid.index)) {
      return getDPDCPostPaidTransactionAmountInfoCells(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DESCOPrePaid.index)) {
      return getDESCOPostPaidTransactionAmountInfoCells(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DESCOPostPaid.index)) {
      return getDESCOPostPaidTransactionAmountInfoCells(controller, payload);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.B2BREFUND.index)) {
      return getB2bRefundInfoCells(controller, payload);
    } else
      return [SizedBox.shrink()];
  }

  List<Widget> getNidTransactionAmountInfoCells(TrnsController controller) {
    return [SizedBox.shrink()];
    // return [
    //   Row(
    //     children: [
    //       InfoCell(
    //           title: "অ্যামাউণ্ট",
    //           text: "৳ ${controller.amountTextController.text}"),
    //       SpaceHorizontalMedium(),
    //       InfoCell(title: "কমিশন", text: controller.chargeAmount.toString()),
    //     ],
    //   ),
    //   Row(
    //     children: [
    //       InfoCell(
    //           title: "টোটাল অ্যামাউণ্ট",
    //           text:
    //               "৳ ${double.parse(controller.amountTextController.text) + controller.chargeAmount}"),
    //       SpaceHorizontalMedium(),
    //       InfoCell(
    //           title: "বর্তমান ব্যালেন্স",
    //           text: controller.walletBanance.toString()),
    //     ],
    //   ),
    // ];
  }

  List<Widget> getCashInTransactionAmountInfoCells(
      TrnsController controller, payload) {
    double charge = controller.chargeAmount;
    // double charge =
    //     (payload != null ? payload['charge'] : controller.chargeAmount);
    double balance = payload != null
        ? controller.walletBanance
        : (controller.walletBanance -
            double.parse(controller.amountTextController.text) +
            charge);
    return [
      payload != null
          ? Row(
              children: [
                InfoCell(
                    title: "transaction_number".tr,
                    text: "${payload['trxId']}",
                    enableCopy: true),
                SpaceHorizontalMedium(),
                InfoCell(
                    title: "সময়",
                    text: DateTime.now().hour.toString() +
                        ':' +
                        DateTime.now().minute.toString()),
              ],
            )
          : SizedBox.shrink(),
      Row(
        children: [
          InfoCell(
              title: "অ্যামাউণ্ট",
              text: "৳ ${controller.amountTextController.text}"),
          SpaceHorizontalMedium(),
          InfoCell(title: "কমিশন", text: "৳ " + (charge).toString()),
        ],
      ),
      Row(
        children: [
          InfoCell(
              title: "টোটাল অ্যামাউণ্ট",
              text:
                  "৳ ${double.parse(controller.amountTextController.text) - charge}"),
          SpaceHorizontalMedium(),
          InfoCell(
              title: "নতুন ব্যালেন্স",
              text: "৳ " + (balance).toStringAsFixed(2)),
        ],
      ),
    ];
  }

  List<Widget> getInsuranceTransactionAmountInfoCells(
      TrnsController controller, payload) {
    // double charge = controller.chargeAmount;
    // double charge =
    // double balance = payload != null
    //     ? controller.walletBanance
    //     : (controller.walletBanance -
    //         double.parse(controller.amountTextController.text) +
    //         charge);
    return [
      payload != null
          ? Row(
              children: [
                InfoCell(
                    title: "transaction_number".tr,
                    text: "${payload['trxId']}",
                    enableCopy: true),
                SpaceHorizontalMedium(),
                InfoCell(
                    title: "সময়",
                    text: DateTime.now().hour.toString() +
                        ':' +
                        DateTime.now().minute.toString()),
              ],
            )
          : SizedBox.shrink(),
      Row(
        children: [
          InfoCell(
              title: "অ্যামাউণ্ট",
              text: "৳ ${controller.amountTextController.text}"),
          SpaceHorizontalMedium(),
          // InfoCell(title: "কমিশন", text: "৳ " + (charge).toString()),
          InfoCell(title: "কমিশন", text: "  -  "),
        ],
      ),
      Row(
        children: [
          InfoCell(
              title: "টোটাল অ্যামাউণ্ট",
              text: "৳ ${double.parse(controller.amountTextController.text)}"),
          SpaceHorizontalMedium(),
          InfoCell(
              title: "বর্তমান ব্যালেন্স",
              text: "৳ " + (controller.walletBanance).toStringAsFixed(2)),
        ],
      ),
    ];
  }

  List<Widget> getDPDCPostPaidTransactionAmountInfoCells(
      TrnsController controller, payload) {
    return [
      payload != null
          ? Row(
              children: [
                InfoCell(
                    title: "transaction_number".tr,
                    text: "${payload['trxId']}",
                    enableCopy: true),
                SpaceHorizontalMedium(),
                InfoCell(
                    title: "সময়",
                    text: DateTime.now().hour.toString() +
                        ':' +
                        DateTime.now().minute.toString()),
              ],
            )
          : SizedBox.shrink(),
      Row(
        children: [
          InfoCell(
              title: "অ্যামাউণ্ট",
              text: "৳ ${controller.amountTextController.text}"),
          SpaceHorizontalMedium(),
          // InfoCell(title: "কমিশন", text: "৳ " + (charge).toString()),
          InfoCell(title: "কমিশন", text: "  -  "),
        ],
      ),
      Row(
        children: [
          InfoCell(
              title: "টোটাল অ্যামাউণ্ট",
              text: "৳ ${double.parse(controller.amountTextController.text)}"),
          SpaceHorizontalMedium(),
          InfoCell(
              title: "বর্তমান ব্যালেন্স",
              text: "৳ " + (controller.walletBanance).toStringAsFixed(2)),
        ],
      ),
    ];
  }

  List<Widget> getDESCOPostPaidTransactionAmountInfoCells(
      TrnsController controller, payload) {
    return [
      payload != null
          ? Row(
              children: [
                InfoCell(
                    title: "transaction_number".tr,
                    text: "${payload['trxId']}",
                    enableCopy: true),
                SpaceHorizontalMedium(),
                InfoCell(
                    title: "সময়",
                    text: DateTime.now().hour.toString() +
                        ':' +
                        DateTime.now().minute.toString()),
              ],
            )
          : SizedBox.shrink(),
      Row(
        children: [
          InfoCell(
              title: "অ্যামাউণ্ট",
              text: "৳ ${controller.amountTextController.text}"),
          SpaceHorizontalMedium(),
          // InfoCell(title: "কমিশন", text: "৳ " + (charge).toString()),
          InfoCell(
              title: "কমিশন", text: controller.chargeAmount.toStringAsFixed(2)),
        ],
      ),
      Row(
        children: [
          InfoCell(
              title: "টোটাল অ্যামাউণ্ট",
              text:
                  "৳ ${double.parse(controller.amountTextController.text) - controller.chargeAmount}"),
          SpaceHorizontalMedium(),
          InfoCell(
              title: "বর্তমান ব্যালেন্স",
              text: "৳ " + (controller.walletBanance).toStringAsFixed(2)),
        ],
      ),
    ];
  }

  List<Widget> getB2bRefundInfoCells(TrnsController controller, payload) {
    return [
      payload != null
          ? Row(
              children: [
                InfoCell(
                    title: "transaction_number".tr,
                    text: "${payload['trxId']}",
                    enableCopy: true),
                SpaceHorizontalMedium(),
                InfoCell(
                    title: "সময়",
                    text: DateTime.now().hour.toString() +
                        ':' +
                        DateTime.now().minute.toString()),
              ],
            )
          : SizedBox.shrink(),
      Row(
        children: [
          InfoCell(
              title: "অ্যামাউণ্ট",
              text: "৳ ${controller.amountTextController.text}"),
          SpaceHorizontalMedium(),
          // InfoCell(title: "কমিশন", text: "৳ " + (charge).toString()),
          InfoCell(title: "কমিশন", text: "  -  "),
        ],
      ),
      Row(
        children: [
          InfoCell(
              title: "টোটাল অ্যামাউণ্ট",
              text: "৳ ${double.parse(controller.amountTextController.text)}"),
          SpaceHorizontalMedium(),
          InfoCell(
              title: "বর্তমান ব্যালেন্স",
              text: "৳ " + (controller.walletBanance).toStringAsFixed(2)),
        ],
      ),
    ];
  }

  List<Widget> getDESCOPrePaidTransactionAmountInfoCells(
      TrnsController controller, payload) {
    return [
      payload != null
          ? Row(
              children: [
                InfoCell(
                    title: "transaction_number".tr,
                    text: "${payload['trxId']}",
                    enableCopy: true),
                SpaceHorizontalMedium(),
                InfoCell(
                    title: "সময়",
                    text: DateTime.now().hour.toString() +
                        ':' +
                        DateTime.now().minute.toString()),
              ],
            )
          : SizedBox.shrink(),
      Row(
        children: [
          InfoCell(
              title: "অ্যামাউণ্ট",
              text: "৳ ${controller.amountTextController.text}"),
          SpaceHorizontalMedium(),
          // InfoCell(title: "কমিশন", text: "৳ " + (charge).toString()),
          InfoCell(title: "কমিশন", text: "  -  "),
        ],
      ),
      Row(
        children: [
          InfoCell(
              title: "টোটাল অ্যামাউণ্ট",
              text: "৳ ${double.parse(controller.amountTextController.text)}"),
          SpaceHorizontalMedium(),
          InfoCell(
              title: "বর্তমান ব্যালেন্স",
              text: "৳ " + (controller.walletBanance).toStringAsFixed(2)),
        ],
      ),
    ];
  }

  Widget getNidTransactionSummary(TrnsController controller) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "To:",
            style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_SMALL, color: PrimaryColor),
          ),
          Text(
            "NID Number: ${controller.nidNumberTextController.text}",
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
          ),
          Text(
            "Correction Type: ${controller.selectedCorrectionType.description}",
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
          ),
        ],
      );
  Widget getCashInTransactionSummary(TrnsController controller) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "To: " + controller.recipientPhoneNumberController.text,
            style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_SMALL, color: PrimaryColor),
          ),
        ],
      );

  Widget getInstitutionTransactionSummary(TrnsController controller) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            getTrnsAppBarTitle(
                transactionType: int.parse(Get.parameters['trnsType'])),
            style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_SMALL, color: PrimaryColor),
          ),
          Text(
            "Student ID: " + controller.recipientPhoneNumberController.text,
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
          ),
          Text(
            "Short Name: " + controller.recipientShortName.text,
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
          ),
        ],
      );
  Widget getInsuranceTransactionSummary(TrnsController controller) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            getTrnsAppBarTitle(
                transactionType: int.parse(Get.parameters['trnsType'])),
            style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_SMALL, color: PrimaryColor),
          ),
          Text(
            "Company Name: " + controller.selectedCompany.description,
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
          ),
          Text(
            "Policy Number: " + controller.policyNumberController.text,
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
          ),
        ],
      );
  Widget getDPDCPostPaidSummary(TrnsController controller) {
    String billingDate =
        "${AppConstants.Months[int.parse(controller.billingMonthController.text.substring(4, 6)) - 1]} ${controller.billingMonthController.text.substring(0, 4)}";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "To: ${controller.selectedCompany.description}",
          style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_SMALL, color: PrimaryColor),
        ),
        Text(
          "customer_number".tr +
              ": ${controller.customerNumberController.text ?? ""}",
          style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
        ),
        Text(
          "bill_month".tr + ": ${billingDate}",
          style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
        ),
      ],
    );
  }

  Widget getDESCOPostPaidSummary(TrnsController controller) {
    // String billingDate =
    //     "${AppConstants.Months[int.parse(controller.billingMonthController.text.substring(4, 6)) - 1]} ${controller.billingMonthController.text.substring(0, 4)}";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "To: ${controller.selectedCompany.description}",
          style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_SMALL, color: PrimaryColor),
        ),
        // Text(
        //   "meter_no".tr + ": ${controller.customerNumberController.text ?? ""}",
        //   style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
        // ),
        Text(
          "bill_number".tr + ": ${controller.customerNumberController.text}",
          style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
        ),
      ],
    );
  }

  Widget getDESCOPrePaidSummary(TrnsController controller) {
    // String billingDate =
    //     "${AppConstants.Months[int.parse(controller.billingMonthController.text.substring(4, 6)) - 1]} ${controller.billingMonthController.text.substring(0, 4)}";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "To: ${controller.selectedCompany.description}",
          style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_SMALL, color: PrimaryColor),
        ),
        Text(
          "meter_no".tr + ": ${controller.customerNumberController.text ?? ""}",
          style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
        ),
      ],
    );
  }

  Widget getB2bRefundSummary(TrnsController controller) {
    // String billingDate =
    //     "${AppConstants.Months[int.parse(controller.billingMonthController.text.substring(4, 6)) - 1]} ${controller.billingMonthController.text.substring(0, 4)}";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "To: DSO (${controller.recipientPhoneNumberController.text})",
          style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_SMALL, color: PrimaryColor),
        ),
      ],
    );
  }

  void resetThisPage(TrnsController controller) {
    controller.isLoading = false;
    controller.ErrorMessage = '';
    controller.pinValid = false;
    pinCodeController.clear();
  }

  void getProcessingDialog() {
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
                  Text("Processing.."),
                  SpaceVerticalMedium(),
                ],
              )),
            ),
          ),
        ),
        barrierDismissible: false);
  }

  void showSuccessDialogWithoutInfo(
      String descText, TrnsController controller) {
    showMessageDialog(
        isError: false,
        bodyContent: Text(
          descText,
          textAlign: TextAlign.center,
        ),
        footerContent: Text(
          'home'.tr,
          style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
        ),
        footerBgColor: PrimaryColor,
        footerWidgetOnTap: () => controller.backToHome());
  }
  //
  // void getSuccessDialog(TrnsController controller, payload) {
  //   String descText = '';
  //   if (Get.parameters['trnsType'] == TrnsType.CashIn.index.toString())
  //     descText =
  //         '৳ ${controller.amountTextController.text} টাকা ট্রান্সফার সফলভাবে সম্পন্ন হয়েছে';
  //   else if (Get.parameters['trnsType'] == TrnsType.Insurance.index.toString())
  //     descText =
  //         "৳ ${controller.amountTextController.text} টাকার Insurance পেমেন্ট সফলভাবে গৃহীত হয়েছে";
  //   else if (Get.parameters['trnsType'] == TrnsType.NIDFees.index.toString())
  //     descText =
  //         "৳ ${controller.amountTextController.text} টাকার NID Service সংক্রান্ত বিল সফলভাবে গৃহীত হয়েছে";
  //
  //   Get.dialog(
  //       WillPopScope(
  //         onWillPop: () => controller.backToHome(),
  //         child: AppDialog(
  //           isDismissible: false,
  //           onClose: () => controller.backToHome(),
  //           child: Container(
  //             child: LayoutBuilder(
  //               builder: (BuildContext lcontext, BoxConstraints lconstraints) =>
  //                   Container(
  //                 height: lcontext.height - 117,
  //                 child: (Column(
  //                   children: [
  //                     Container(
  //                       height: 83,
  //                       width: 83,
  //                       decoration: BoxDecoration(
  //                           color: Colors.white,
  //                           // shape: BoxShape.circle,
  //                           borderRadius:
  //                               BorderRadius.all(Radius.circular(100)),
  //                           border: Border.all(width: 4, color: PrimaryColor)),
  //                       child: Icon(
  //                         Icons.done,
  //                         color: PrimaryColor,
  //                         size: 48,
  //                       ),
  //                     ),
  //                     SpaceVerticalMedium(),
  //                     Text("congratulations".tr),
  //                     SpaceVerticalMedium(),
  //                     Text(
  //                       descText,
  //                       textAlign: TextAlign.center,
  //                     ),
  //                     SpaceVerticalMedium(),
  //                     CardWrap(
  //                       cardWidth: double.maxFinite,
  //                       color: COLOR_INPUT_TEXT_BACKGROUND,
  //                       child: Padding(
  //                         padding: const EdgeInsets.all(15.0),
  //                         child: getTransactionSummary(controller),
  //                       ),
  //                     ),
  //                     SpaceVerticalMedium(),
  //                     ...getTransactionAmountInfoCells(
  //                         controller: controller, payload: payload),
  //                     // ...getTransactionAmountInfoCells(
  //                     //     controller: controller, payload: payload),
  //                     Expanded(
  //                       child: Container(
  //                         child: GestureDetector(
  //                           onTap: () => controller.backToHome(),
  //                           child: Column(
  //                             children: [
  //                               Expanded(
  //                                 child: Container(
  //                                   alignment: Alignment.bottomCenter,
  //                                   child: Icon(
  //                                     Icons.home,
  //                                     color: PrimaryColor,
  //                                     size: 36,
  //                                   ),
  //                                 ),
  //                               ),
  //                               Text(
  //                                 "home".tr,
  //                                 style: TextStyle(
  //                                   fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
  //                                   color: PrimaryColor,
  //                                 ),
  //                               )
  //                             ],
  //                           ),
  //                         ),
  //                       ),
  //                     ),
  //                   ],
  //                 )),
  //               ),
  //             ),
  //           ),
  //         ),
  //       ),
  //       barrierDismissible: false);
  // }

  void getSuccessDialog(TrnsController controller, payload) {
    String descText = '';
    if (Get.parameters['trnsType'] == TrnsType.CashIn.index.toString())
      descText =
          '৳ ${controller.amountTextController.text} টাকা ট্রান্সফার সফলভাবে সম্পন্ন হয়েছে';
    else if (Get.parameters['trnsType'] == TrnsType.Insurance.index.toString())
      descText =
          "৳ ${controller.amountTextController.text} টাকার Insurance পেমেন্ট সফলভাবে গৃহীত হয়েছে";
    else if (Get.parameters['trnsType'] == TrnsType.NIDFees.index.toString())
      descText =
          "৳ ${controller.amountTextController.text} টাকার NID Service সংক্রান্ত বিল সফলভাবে গৃহীত হয়েছে";
    else if (Get.parameters['trnsType'] == TrnsType.B2BREFUND.index.toString())
      descText =
          'আপনার ৳ ${controller.amountTextController.text} টাকার ই-মানি রিকুয়েস্ট সফলভাবে গৃহীত হয়েছে।';
    else if (Get.parameters['trnsType'] ==
        TrnsType.DescoPrepaid.index.toString())
      descText =
          '৳ ${controller.amountTextController.text} টাকার বিল পেমেন্ট সফলভাবে সম্পন্ন হয়েছে।';

    showMessageDialog(
        onClose: () => controller.backToHome(),
        isDismissible: false,
        isError: false,
        bodyContent: Column(
          children: [
            Text(
              "congratulations".tr,
              style: TextStyle(
                  color: PrimaryColor,
                  fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE + 2),
            ),
            SpaceVerticalMedium(),
            Text(
              descText,
              textAlign: TextAlign.center,
            ),
            SpaceVerticalMedium(),
            CardWrap(
              cardWidth: double.maxFinite,
              color: COLOR_INPUT_TEXT_BACKGROUND,
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: getTransactionSummary(controller),
              ),
            ),
            SpaceVerticalMedium(),
            ...getTransactionAmountInfoCells(
                controller: controller, payload: payload),
          ],
        ),
        footerContent: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              ImageConstants.home_solid,
              width: 30,
              color: PrimaryColor,
            ),
            Text(
              'home'.tr,
              style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_LARGE, color: PrimaryColor),
            ),
          ],
        ),
        // footerBgColor: PrimaryColor,
        footerWidgetOnTap: () => controller.backToHome());

    // Get.dialog(
    //     WillPopScope(
    //       onWillPop: () => controller.backToHome(),
    //       child: AppDialog(
    //         isDismissible: false,
    //         onClose: () => controller.backToHome(),
    //         child: Container(
    //           child: LayoutBuilder(
    //             builder: (BuildContext lcontext, BoxConstraints lconstraints) =>
    //                 Container(
    //               height: lcontext.height - 117,
    //               child: (Column(
    //                 children: [
    //                   Container(
    //                     height: 83,
    //                     width: 83,
    //                     decoration: BoxDecoration(
    //                         color: Colors.white,
    //                         // shape: BoxShape.circle,
    //                         borderRadius:
    //                             BorderRadius.all(Radius.circular(100)),
    //                         border: Border.all(width: 4, color: PrimaryColor)),
    //                     child: Icon(
    //                       Icons.done,
    //                       color: PrimaryColor,
    //                       size: 48,
    //                     ),
    //                   ),
    //                   SpaceVerticalMedium(),
    //                   Text("congratulations".tr),
    //                   SpaceVerticalMedium(),
    //                   Text(
    //                     descText,
    //                     textAlign: TextAlign.center,
    //                   ),
    //                   SpaceVerticalMedium(),
    //                   CardWrap(
    //                     cardWidth: double.maxFinite,
    //                     color: COLOR_INPUT_TEXT_BACKGROUND,
    //                     child: Padding(
    //                       padding: const EdgeInsets.all(15.0),
    //                       child: getTransactionSummary(controller),
    //                     ),
    //                   ),
    //                   SpaceVerticalMedium(),
    //                   ...getTransactionAmountInfoCells(
    //                       controller: controller, payload: payload),
    //                   // ...getTransactionAmountInfoCells(
    //                   //     controller: controller, payload: payload),
    //                   Expanded(
    //                     child: Container(
    //                       child: GestureDetector(
    //                         onTap: () => controller.backToHome(),
    //                         child: Column(
    //                           children: [
    //                             Expanded(
    //                               child: Container(
    //                                 alignment: Alignment.bottomCenter,
    //                                 child: Icon(
    //                                   Icons.home,
    //                                   color: PrimaryColor,
    //                                   size: 36,
    //                                 ),
    //                               ),
    //                             ),
    //                             Text(
    //                               "home".tr,
    //                               style: TextStyle(
    //                                 fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
    //                                 color: PrimaryColor,
    //                               ),
    //                             )
    //                           ],
    //                         ),
    //                       ),
    //                     ),
    //                   ),
    //                 ],
    //               )),
    //             ),
    //           ),
    //         ),
    //       ),
    //     ),
    //     barrierDismissible: false);
  }

  void getErrorDialog(TrnsController controller, String errorText) {
    Get.dialog(
        WillPopScope(
          onWillPop: () {
            Get.back();
            resetThisPage(controller);
            controller.update();
          },
          child: AppDialog(
            // onClose: () {
            //   Get.back();
            //   resetThisPage(controller);
            //   controller.update();
            // },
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
                        controller.update();
                      },
                      child: CardWrap(
                        cardWidth: double.maxFinite,
                        cardHeight: 51,
                        color: ErrorColor,
                        child: Container(
                          child: Center(
                              child: Text(
                            "আবার চেষ্টা করুন",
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

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
        child: GetBuilder<TrnsController>(initState: (_) {
      TrnsController controller = Get.find<TrnsController>();
      resetThisPage(controller);
      controller.isLoading = true;
      controller.checkBalanceAndFetchCharges();
    }, builder: (controller) {
      return Scaffold(
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.only(
              left: AppLeftPadding,
              right: AppRightPadding,
              bottom: FooterButtonPadding),
          child: LayoutBuilder(
            builder: (BuildContext lcontext, BoxConstraints lconstraints) =>
                Container(
              width: lconstraints.maxWidth,
              decoration: BoxDecoration(
                // shape: BoxShape.circle,
                borderRadius: BorderRadius.all(Radius.circular(100)),
              ),
              child: ConfirmationSlider(
                disabled: !controller.pinValid,
                text: 'slide_to_pay'.tr,
                backgroundColorEnd: Colors.green,
                onConfirmation: () {
                  controller.transactionSubmit(
                      this, int.parse(Get.parameters['trnsType']));
                },
              ),
            ),
          ),
        ),
        appBar: CustomAppBar(
            title: getTrnsAppBarTitle(
                transactionType: int.parse(Get.parameters['trnsType']),
                overWriteTitle: controller.selectedCompany != null
                    ? controller.selectedCompany.description
                    : '')),
        body: controller.isLoading
            ? Container(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            : controller.ErrorMessage != ""
                ? Container(
                    child: Center(
                        child: Text(
                    controller.ErrorMessage,
                    style: TextStyle(color: ErrorColor),
                  )))
                : SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.only(
                          left: AppLeftPadding,
                          right: AppRightPadding,
                          top: 30),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Text(
                              "লেনদেনের বিবরণী",
                              style: TextStyle(
                                  fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE),
                            ),
                          ),
                          SpaceVerticalMedium(),
                          CardWrap(
                            boxConstraints: new BoxConstraints(
                              minHeight: 63.0,
                            ),
                            cardWidth: double.maxFinite,
                            color: COLOR_INPUT_TEXT_BACKGROUND,
                            child: Padding(
                              padding: const EdgeInsets.all(15.0),
                              child: getTransactionSummary(controller),
                            ),
                          ),
                          SpaceVerticalMedium(),
                          ...getTransactionAmountInfoCells(
                              controller: controller),
                          SpaceVerticalMedium(),
                          Center(
                            child: Text(
                              "সঠিকভাবে আপনার পিন নাম্বার লিখুন",
                            ),
                          ),
                          SpaceVerticalMedium(),
                          PinCodeTextField(
                            controller: pinCodeController,
                            obscureText: true,
                            appContext: context,
                            length: 4,
                            // obscureText: signinController.obscurePin.value,
                            animationType: AnimationType.fade,
                            pinTheme: PinTheme(
                              shape: PinCodeFieldShape.box,
                              borderRadius: BorderRadius.circular(5),
                              fieldHeight: SizeConfig.screenHeight * 0.07,
                              fieldWidth:
                                  (SizeConfig.screenWidth - (40 + 120)) / 4,
                              activeColor: Colors.grey.withOpacity(.5),
                              selectedColor: PrimaryColor,
                              inactiveColor: Colors.grey.withOpacity(.5),
                              inactiveFillColor: Colors.white,
                              activeFillColor: Colors.white,
                              selectedFillColor: Colors.white,
                            ),
                            animationDuration: Duration(milliseconds: 300),
                            backgroundColor: Colors.white,
                            enableActiveFill: true,

                            keyboardType: TextInputType.number,
                            boxShadows: [ShadowMedium],
                            //errorAnimationController: errorController,
                            // controller: ctrl1,
                            onCompleted: (v) {
                              print("Completed");
                              controller.pinValid = true;
                              controller.update();
                            },
                            onChanged: (value) {
                              // if (value.length == 4) {
                              //   controller.pinValid = true;
                              // }
                              print(value);
                              controller.pinValid = false;
                            },
                            beforeTextPaste: (text) {
                              print("Allowing to paste $text");
                              //if you return true then it will show the paste confirmation dialog. Otherwise if false, then nothing will happen.
                              //but you can show anything you want here, like your pop up saying wrong paste format or etc
                              return false;
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
      );
    }));
  }
}

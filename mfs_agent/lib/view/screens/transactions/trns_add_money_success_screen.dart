import 'package:agentapp/helper/colors_utils.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:agentapp/helper/route_helper.dart';

import '../../../controller/add_money_controller.dart';
import '../../../helper/ui_utils.dart';
import '../../../models/transaction/transaction_info_model.dart';
import '../../../models/transaction/transaction_summary_info_model.dart';
import '../../../services/receipt_service.dart';
import '../../../util/dimensions.dart';
import '../../commonComponents/card.dart';
import '../../commonComponents/custom_app_bar.dart';
import '../../commonComponents/custom_download_button.dart';
import '../../commonComponents/footer_button.dart';
import '../../commonComponents/transaction/transaction_info_widget.dart';

class TrnsAddMoneySuccessScreen extends StatefulWidget {
  const TrnsAddMoneySuccessScreen({super.key});

  @override
  State<TrnsAddMoneySuccessScreen> createState() =>
      _TrnsAddMoneySummaryScreen();
}

class _TrnsAddMoneySummaryScreen extends State<TrnsAddMoneySuccessScreen> {
  final controller = Get.find<AddMoneyController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.grey[50],
      appBar: CustomAppBar(title: 'add_money'.tr, showLeadingIcon: false),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(
          left: AppLeftPadding,
          right: AppRightPadding,
          bottom: AppRightPadding,
        ),
        child: Obx(() {
          if (controller.isButtonLoading.value) {
            return Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(PrimaryColor),
              ),
            );
          }

          return FooterButton(
            title: 'home'.tr,
            fontSize: Dimensions.FONT_SIZE_DEFAULT,
            onPress: () {
              controller.resetState();
              Get.offAllNamed(RouteHelper.getDashboardRoute());
            },
          );
        }),
      ),
      body: Padding(
        padding: EdgeInsets.only(
          left: AppLeftPadding,
          right: AppRightPadding,
          top: AppRightPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "congratulations".tr,
                    style: TextStyle(
                      color: PrimaryColor,
                      fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE + 2,
                    ),
                  ),
                  SpaceVerticalMedium(),
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: TextStyle(color: Colors.black),
                      children: <TextSpan>[
                        TextSpan(text: "add_money".tr),
                        TextSpan(
                          text: " ৳ ${controller.amountTextController.text} ",
                          style: TextStyle(color: PrimaryColor),
                        ),
                        TextSpan(text: 'transferred_successfully'.tr),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SpaceVerticalMedium(),
            Text(
              "billing_information".tr,
              style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                fontWeight: FontWeight.w400,
              ),
            ),
            SpaceVerticalVerySmall(),
            horizontalLine(),
            SpaceVerticalMedium(),
            CardWrap(
              boxConstraints: BoxConstraints(minHeight: 63.0),
              cardWidth: double.maxFinite,
              color: COLOR_INPUT_TEXT_BACKGROUND,
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: getTransactionSummary(
                  info: TransactionSummaryInfoModel(
                    transactionId: controller.transactionId,
                    toAccountHolderText: "account_holder_name",
                    toAccountHolderValue: controller.accountHolderName,
                    accountNumberValue: controller.accountNumber,
                  ),
                ),
              ),
            ),
            SpaceVerticalMedium(),
            TransactionInfoWidget(
              transactionId: controller.transactionId,
              newBalance: controller.currentBalance.value,
              rows: [
                TransactionRow(
                  cells: [
                    InfoCellModel(
                      title: "amount".tr,
                      text: "৳ ${controller.amount.toStringAsFixed(2)}",
                    ),
                    InfoCellModel(title: "commission".tr, text: "0.00"),
                  ],
                ),
                TransactionRow(
                  cells: [
                    InfoCellModel(
                      title: "charge".tr,
                      text: "৳ ${controller.transactionFee.toStringAsFixed(2)}",
                    ),
                    InfoCellModel(
                      title: "net_amount".tr,
                      text: "৳ ${controller.totalAmount.toStringAsFixed(2)}",
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget getTransactionSummary({required TransactionSummaryInfoModel info}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 1,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: summaryInfo(info),
            ),
          ),
        ),

        /// Download Receipt Button
        info.transactionId != null && info.transactionId!.isNotEmpty
            ? CustomDownloadButton(
                text: 'download_receipt'.tr.toUpperCase(),
                onPressed: () {
                  Get.toNamed(
                    RouteHelper.getReceiptDetailsRoute(),
                    arguments: [
                      {"transactionId": info.transactionId},
                      {
                        "transactionType": ReceiptService.getServiceCode(
                          ServiceType.School_Payment,
                        ),
                      },
                    ],
                    preventDuplicates: false,
                  );
                },
              )
            : SizedBox.shrink(),
      ],
    );
  }

  List<Widget> summaryInfo(TransactionSummaryInfoModel info) {
    return [
      Text(
        "${info.toAccountHolderText?.tr}: ${info.toAccountHolderValue}",
        style: TextStyle(
          fontSize: Dimensions.FONT_SIZE_SMALL,
          color: PrimaryColor,
        ),
      ),
      Text(
        "${info.accountNumberText?.tr}: ${info.accountNumberValue}",
        style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
      ),
    ];
  }
}

// class TrnsAddMoneySuccessScreen extends StatelessWidget {
//   const TrnsAddMoneySuccessScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     // Get data from arguments
//     final String accountHolderName = Get.arguments?['accountHolderName'] ?? '';
//     final String accountNumber = Get.arguments?['accountNumber'] ?? '';
//     final double amount = Get.arguments?['amount'] ?? 0.0;
//     final double fee = Get.arguments?['fee'] ?? 0.0;
//     final double newBalance = Get.arguments?['newBalance'] ?? 0.0;
//     final String transactionId = Get.arguments?['transactionId'] ?? '';
//     final String dateTime = Get.arguments?['dateTime'] ?? '';

//     return Scaffold(
//       backgroundColor: Color(0xFFE8F5E9),
//       body: SafeArea(
//         child: Padding(
//           padding: EdgeInsets.all(24),
//           child: SingleChildScrollView(
//             child: Column(
//               children: [
//                 // Tap logo
//                 Container(
//                   width: 100,
//                   height: 100,
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(20),
//                     boxShadow: [
//                       BoxShadow(
//                             color: Colors.black.withValues(alpha: 0.1),
//                         blurRadius: 10,
//                         spreadRadius: 2,
//                       ),
//                     ],
//                   ),
//                   child: Center(
//                     child: Image.asset(
//                       'assets/image/tap_logo.png',
//                       width: 70,
//                       height: 70,
//                       fit: BoxFit.contain,
//                       errorBuilder: (context, error, stackTrace) {
//                         return Icon(
//                           Icons.account_balance_wallet,
//                           size: 50,
//                           color: PrimaryColor,
//                         );
//                       },
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: 24),
//                 // Name and phone
//                 if (accountHolderName.isNotEmpty)
//                   Text(
//                     accountHolderName,
//                     style: TextStyle(
//                       fontSize: 20,
//                       fontWeight: FontWeight.w600,
//                       color: Colors.black87,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                 if (accountHolderName.isNotEmpty) SizedBox(height: 4),
//                 if (accountNumber.isNotEmpty)
//                   Text(
//                     accountNumber,
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.w500,
//                       color: Colors.black54,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                 if (accountNumber.isNotEmpty) SizedBox(height: 32),
//                 Divider(thickness: 1, color: Colors.grey[300]),
//                 SizedBox(height: 24),
//                 // Add Money From section
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       'Add Money From\nTrust Bank',
//                       style: TextStyle(
//                         fontSize: 15,
//                         color: Colors.grey[700],
//                         height: 1.4,
//                       ),
//                     ),
//                     Text(
//                       '৳ ${amount.toStringAsFixed(2)}',
//                       style: TextStyle(
//                         fontSize: 32,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.black87,
//                       ),
//                     ),
//                   ],
//                 ),
//                 SizedBox(height: 48),
//                 // Success card
//                 Container(
//                   width: double.infinity,
//                   padding: EdgeInsets.all(24),
//                   decoration: BoxDecoration(
//                     color: PrimaryColor,
//                     borderRadius: BorderRadius.circular(12),
//                     boxShadow: [
//                       BoxShadow(
//                         color: PrimaryColor.withValues(alpha: 0.3),
//                         blurRadius: 15,
//                         spreadRadius: 2,
//                         offset: Offset(0, 4),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     children: [
//                       // Success icon
//                       Container(
//                         width: 70,
//                         height: 70,
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           shape: BoxShape.circle,
//                         ),
//                         child: Icon(
//                           Icons.check,
//                           size: 45,
//                           color: PrimaryColor,
//                         ),
//                       ),
//                       SizedBox(height: 20),
//                       // Success text
//                       Text(
//                         'Transaction Successful',
//                         style: TextStyle(
//                           fontSize: 22,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.white,
//                         ),
//                       ),
//                       SizedBox(height: 16),
//                       // Transaction details
//                       Text(
//                         'Received Tk ${amount.toStringAsFixed(2)} from Trust Bank.\nFee Tk ${fee.toStringAsFixed(2)}. Balance Tk ${newBalance.toStringAsFixed(2)}.\nTxID: $transactionId at $dateTime',
//                         style: TextStyle(
//                           fontSize: 14,
//                           color: Colors.white,
//                           height: 1.5,
//                         ),
//                         textAlign: TextAlign.center,
//                       ),
//                     ],
//                   ),
//                 ),
//                 SizedBox(height: 32),
//                 // Home button
//                 SizedBox(
//                   width: double.infinity,
//                   height: 56,
//                   child: OutlinedButton(
//                     onPressed: () {
//                       Get.offAllNamed(RouteHelper.getDashboardRoute());
//                     },
//                     style: OutlinedButton.styleFrom(
//                       side: BorderSide(color: PrimaryColor, width: 2),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       backgroundColor: Colors.white,
//                     ),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Text(
//                           'HOME',
//                           style: TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                             color: PrimaryColor,
//                             letterSpacing: 1,
//                           ),
//                         ),
//                         SizedBox(width: 8),
//                         Icon(
//                           Icons.arrow_forward,
//                           color: PrimaryColor,
//                           size: 24,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

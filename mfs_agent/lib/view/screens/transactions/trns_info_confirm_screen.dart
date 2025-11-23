import 'package:agentapp/controller/trns_controller.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/dynamic_response_payload.dart';
import 'package:agentapp/models/fees_and_charges_model.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/bottom_widget.dart';
import 'package:agentapp/view/commonComponents/card.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class TrnsInfoConfirmScreen extends StatelessWidget {
  FeesAndChargesModel feesAndCharges = new FeesAndChargesModel();

  List<Widget> companyHeaderInfo(TrnsController controller) => [
    Text(
      "to".tr + ': ',
      style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
    ),
    SpaceHorizontalMedium(),
    Expanded(
      child: Text(
        controller.selectedCompany!.description!,
        style: TextStyle(color: SubTextColor),
      ),
    ),
    SpaceHorizontalMedium(),
    Container(
      child: CachedNetworkImage(
        imageUrl: controller.selectedCompany!.iconSource!,
        height: 40,
        width: 40,
        fit: BoxFit.contain,
        placeholder: (context, url) => CircularProgressIndicator(),
        errorWidget: (context, url, error) =>
            Image.asset(ImageConstants.TAP_LOGO, fit: BoxFit.contain),
      ),
      // Image.network(controller.selectedCompany!.iconSource!,
      //     height: 40, width: 40, fit: BoxFit.contain),
    ),
  ];
  List<Widget> nidHeaderInfo() => [
    Text(
      "nid_fees".tr,
      style: TextStyle(
        fontSize: Dimensions.FONT_SIZE_DEFAULT,
        color: SubTextColor,
      ),
    ),
    Container(
      child: SvgPicture.asset(
        ImageConstants.nidSvg,
        height: 23,
        fit: BoxFit.fitHeight,
        color: PrimaryColor,
      ),
    ),
  ];

  Widget getHeaderInfo(controller) {
    List<Widget> contents = [SizedBox.shrink()];
    if ((int.parse(Get.parameters['trnsType']!) == TrnsType.NIDFees.index)) {
      contents = nidHeaderInfo();
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.DPDCPostPaid.index)) {
      contents = companyHeaderInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.DPDCPrePaid.index)) {
      contents = companyHeaderInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.Institution.index)) {
      contents = companyHeaderInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.DESCOPrePaid.index)) {
      contents = companyHeaderInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.DESCOPostPaid.index)) {
      contents = companyHeaderInfo(controller);
    }
    // Ek Pay
    else if ((int.parse(Get.parameters['trnsType']!) ==
            TrnsType.WASADE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.WASAKE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.BAKHRE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.WZPDCE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.JALGE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.KGDCL.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.PASGE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.LNTXE.index)) {
      contents = companyHeaderInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.REBPostpaid.index)) {
      contents = companyHeaderInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.BPDBPR.index)) {
      contents = companyHeaderInfo(controller);
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: contents,
    );
  }

  Widget InstitutionSummaryInfo(TrnsController controller) {
    return Column(
      children: [
        CardWrap(
          cardWidth: double.maxFinite,
          color: COLOR_INPUT_TEXT_BACKGROUND,
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'student_id'.tr +
                      ' : ${controller.recipientPhoneNumberController.text}',
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                if (controller.selectedCompany!.flow == 2) ...[
                  Text(
                    'bill_month'.tr +
                        ' : ${controller.billMonths[controller.institutionBillMonth]}',
                    style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                  ),
                ] else ...[
                  Text(
                    'short_name'.tr +
                        ' : ${controller.recipientShortName.text}',
                    style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                  ),
                  Text(
                    'number_of_months'.tr +
                        ' : ${controller.noOfMonths.toString()}',
                    style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                  ),
                ],
              ],
            ),
          ),
        ),
        SpaceVerticalMedium(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            RichText(
              text: TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: "${'bill_status'.tr}: ",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  TextSpan(
                    text: 'Unpaid',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: ErrorColor,
                    ),
                  ),
                ],
              ),
            ),
            RichText(
              text: TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: "${'due_amount'.tr}: ",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  TextSpan(
                    text: "৳ ${controller.amountTextController.text}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: ErrorColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Generate Dynamic Billing Info List from api payload.
  List<Widget> generateDynamicWidgets(List<Payload> payload) {
    return payload
        .where((item) => item.key != "hasCustomAmount")
        .map<Widget>(
          (item) => billingInfoList(key: item.label!, value: item.value!),
        )
        .toList();
  }

  /// Function to populate dynamic widget from api response
  Widget DynamicInstitutionSummaryInfo(TrnsController controller) {
    return Column(
      children: [
        CardWrap(
          cardWidth: double.maxFinite,
          color: COLOR_INPUT_TEXT_BACKGROUND,
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: generateDynamicWidgets(
                controller.institutePreviewPaymentModel!.payload!,
              ),
              // Generate from here
            ),
          ),
        ),
        SpaceVerticalMedium(),

        /// Show due amount and bill status if bill amount is greater than 0
        if (double.parse(controller.institutePreviewPaymentModel!.billAmount!) >
            0) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: TextSpan(
                  children: <TextSpan>[
                    TextSpan(
                      text: "${'bill_status'.tr}: ",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    TextSpan(
                      text: 'Unpaid',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: ErrorColor,
                      ),
                    ),
                  ],
                ),
              ),
              RichText(
                text: TextSpan(
                  children: <TextSpan>[
                    TextSpan(
                      text: "${'due_amount'.tr}: ",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    TextSpan(
                      text:
                          "৳ ${controller.institutePreviewPaymentModel!.billAmount!}",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: ErrorColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget DPDCPostPaidSummaryInfo(TrnsController controller) {
    String billingDate =
        "${AppConstants.Months[int.parse(controller.billingMonthController.text.substring(4, 6)) - 1]} ${controller.billingMonthController.text.substring(0, 4)}";
    String billingMonth = billingDate.split(" ").first.trim();
    String billingYear = billingDate.split(" ").last.trim();
    return Column(
      children: [
        CardWrap(
          cardWidth: double.maxFinite,
          color: COLOR_INPUT_TEXT_BACKGROUND,
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "customer_number".tr +
                      ": ${controller.customerNumberController.text ?? ""}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                Text(
                  "customer_name".tr + ": ${controller.customerName ?? ""}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                Text(
                  "location_code".tr +
                      ": ${controller.locationCodeController.text}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),

                // Text(
                //   "bill_month".tr + ": ${billingDate}",
                //   style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                // ),
                Text(
                  "bill_month".tr + ": $billingMonth",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                Text(
                  "bill_year".tr + ": $billingYear",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                Text(
                  "last_date_of_payment_2".tr +
                      ": ${controller.lastDateOfPayment}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
              ],
            ),
          ),
        ),
        SpaceVerticalMedium(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            RichText(
              text: TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: "${'bill_status'.tr}: ",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  TextSpan(
                    text: 'Unpaid',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: ErrorColor,
                    ),
                  ),
                ],
              ),
            ),
            RichText(
              text: TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: "${'due_amount_2'.tr}: ",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  TextSpan(
                    text: "৳ ${controller.amountTextController.text}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: ErrorColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget DPDCPrePaidSummaryInfo(TrnsController controller) {
    return Column(
      children: [
        CardWrap(
          cardWidth: double.maxFinite,
          color: COLOR_INPUT_TEXT_BACKGROUND,
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "customer_number".tr +
                      ": ${controller.customerNumberController.text ?? ""}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                Text(
                  "customer_name".tr +
                      ": ${controller.dpdcFetchModal!.customerName ?? ""}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                Text(
                  "tariffProgram".tr +
                      ": ${controller.dpdcFetchModal!.tariffProgram}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                Text(
                  "meter_number".tr + ": ${controller.dpdcFetchModal!.meterNo}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                Text(
                  "meter_type".tr + ": ${controller.dpdcFetchModal!.meterType}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget DESCOPreSummaryInfo(TrnsController controller) {
    if (controller.billBreakdown == null || controller.billBreakdown == '')
      return SizedBox.shrink();
    List parts = controller.billBreakdown!.trim().split(';');
    return Column(
      children: [
        CardWrap(
          cardWidth: double.maxFinite,
          color: COLOR_INPUT_TEXT_BACKGROUND,
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Breakup for Tk ${controller.amountTextController.text ?? ""}",
                  style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_SMALL,
                    color: PrimaryColor,
                  ),
                ),
                ...parts.map(
                  (e) => Text(
                    e.trim(),
                    style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                  ),
                ),
              ],
            ),
          ),
        ),
        SpaceVerticalMedium(),
      ],
    );
  }

  Widget DESCOPostPaidSummaryInfo(TrnsController controller) {
    return Column(
      children: [
        CardWrap(
          cardWidth: double.maxFinite,
          color: COLOR_INPUT_TEXT_BACKGROUND,
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ((int.parse(Get.parameters['trnsType']!) ==
                            TrnsType.NESCOPostpaid.index) &&
                        controller.customerName != "")
                    ? Text(
                        "customer_name".tr + ": ${controller.customerName}",
                        style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                      )
                    : SizedBox.shrink(),
                Text(
                  "bill_number".tr +
                      ": ${controller.customerNumberController.text}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                // Text(
                //   "meter_no".tr +
                //       " ${controller.customerNumberController.text}",
                //   style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                // ),
                Text(
                  "bill_due".tr + ": ৳${controller.amountTextController.text}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                // Text(
                //   "last_date_of_payment".tr + ": 11/12/2021",
                //   style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                // ),
              ],
            ),
          ),
        ),
        SpaceVerticalMedium(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            RichText(
              text: TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: "${'bill_status'.tr}: ",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  TextSpan(
                    text: 'Unpaid',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: ErrorColor,
                    ),
                  ),
                ],
              ),
            ),
            RichText(
              text: TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: "${'due_amount'.tr}: ",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  TextSpan(
                    text: "৳ ${controller.amountTextController.text}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: ErrorColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Billing Info for Bakhrabad Gas (BAKHRE) Summary
  List<Widget> BAKHRESummary(TrnsController controller) {
    return [
      Text(
        "customer_online_code".tr +
            ": ${controller.customerNumberController.text}",
        style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
      ),
      Text(
        "mobile_number".tr + ": ${controller.ekPayMobileNumberController.text}",
        style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
      ),
      Text(
        "bill_number".tr + ": ${controller.customerNumberController.text}",
        style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
      ),
      Text(
        "bill_due".tr + ": ৳${controller.amountTextController.text}",
        style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
      ),
      if (controller.ekPayDueDate != null && controller.ekPayDueDate != '')
        Text(
          "last_date_of_payment".tr + ": ${controller.ekPayDueDate}",
          style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
        ),
    ];
  }

  /// Billing Info for West Zone Post Paid (WZPDCE) Summary
  List<Widget> WZPDCESummary(TrnsController controller) {
    return [
      Text(
        "account_number".tr + ": ${controller.customerNumberController.text}",
        style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
      ),
      Text(
        "bill_due".tr + ": ৳${controller.amountTextController.text}",
        style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
      ),
      if (controller.ekPayDueDate != null && controller.ekPayDueDate != '')
        Text(
          "last_date_of_payment".tr + ": ${controller.ekPayDueDate}",
          style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
        ),
    ];
  }

  /// Billing Info for Dhaka Washa / Khulna Wasa Summary
  List<Widget> WASASummary(TrnsController controller) {
    return [
      Text(
        "bill_number".tr + ": ${controller.customerNumberController.text}",
        style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
      ),
      (int.parse(Get.parameters['trnsType']!) == TrnsType.WASAKE.index)
          ? Text(
              "bill_type".tr + ": ${controller.selectedEkPayBillType}",
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
            )
          : SizedBox.shrink(),
      // Text(
      //   "bill_due".tr + ": ৳${controller.amountTextController.text}",
      //   style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
      // ),
      // if (controller.ekPayDueDate != null && controller.ekPayDueDate != '')
      //   Text(
      //     "last_date_of_payment".tr + ": ${controller.ekPayDueDate}",
      //     style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
      //   ),
    ];
  }

  /// Billing Info for Jalalabad Gas Summary
  List<Widget> JALGESummary(TrnsController controller) {
    return [
      Text(
        "account_number".tr + ": ${controller.customerNumberController.text}",
        style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
      ),
      Text(
        "mobile_number".tr + ": ${controller.ekPayMobileNumberController.text}",
        style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
      ),
      if (controller.customerName != null && controller.customerName != '')
        Text(
          "customer_name".tr + ": ${controller.customerName}",
          style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
        ),
      if (controller.ekPayDueDate != null && controller.ekPayDueDate != '')
        Text(
          "due_date".tr + ": ${controller.ekPayDueDate}",
          style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
        ),
      Text(
        "total".tr + ": ৳${controller.amountTextController.text}",
        style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
      ),
    ];
  }

  /// Widget to render Billing Info of a transaction using key, value pair.
  ///
  /// Ex: Account Number : 123456
  ///
  /// Here, Account Number is the key, 123456 is the value.
  Widget billingInfoList({required String key, required String value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 1,
            child: Text(
              key,
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
            ),
          ),
          Expanded(
            flex: 1,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ": ",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                Expanded(
                  child: Text(
                    value,
                    style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Billing Info for Karnaphuli Gas Summary.
  List<Widget> KGDCLSummary(TrnsController controller) {
    return [
      billingInfoList(
        key: "account_number".tr,
        value: controller.customerNumberController.text,
      ),
      billingInfoList(
        key: "mobile_number".tr,
        value: controller.ekPayMobileNumberController.text,
      ),
      if (controller.customerName != null && controller.customerName != '')
        billingInfoList(
          key: "customer_name".tr,
          value: controller.customerName!,
        ),
      if (controller.ekPayDueDate != null && controller.ekPayDueDate != '')
        billingInfoList(key: "due_date".tr, value: controller.ekPayDueDate!),
      billingInfoList(
        key: "total".tr,
        value: controller.amountTextController.text,
      ),
    ];
  }

  /// Billing Info for Pacschimanchal Gas (PASGE) Summary
  List<Widget> PASGESummary(TrnsController controller) {
    return [
      Text(
        "account_number".tr + ": ${controller.customerNumberController.text}",
        style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
      ),
      Text(
        "mobile_number".tr + ": ${controller.ekPayMobileNumberController.text}",
        style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
      ),
      // Text(
      //   "bill_month".tr + ": Feb 2022",
      //   style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
      // ),
      // Text(
      //   "bill_year".tr + ": 2022",
      //   style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
      // ),
      // Text(
      //   "due_date".tr + ": 2022",
      //   style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
      // ),
      if (controller.ekPayDueDate != null && controller.ekPayDueDate != '')
        Text(
          "last_date_of_payment".tr + ": ${controller.ekPayDueDate}",
          style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
        ),
      // Text(
      //   "late_fee".tr + ": ৳100",
      //   style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
      // ),
      Text(
        "total".tr + ": ৳${controller.amountTextController.text}",
        style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
      ),
    ];
  }

  /// Billing Info for Land Tax (LNTXE) Summary
  List<Widget> LNTXESummary(TrnsController controller) {
    return [
      Text(
        "tax_number".tr + ": ${controller.customerNumberController.text}",
        style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
      ),
      if (controller.ekPayDueDate != null && controller.ekPayDueDate != '')
        Text(
          "last_date_of_payment".tr + ": ${controller.ekPayDueDate}",
          style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
        ),
    ];
  }

  Widget EkPaySummaryInfo(TrnsController controller) {
    return Column(
      children: [
        CardWrap(
          cardWidth: double.maxFinite,
          color: COLOR_INPUT_TEXT_BACKGROUND,
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (int.parse(Get.parameters['trnsType']!) ==
                    TrnsType.BAKHRE.index)
                  ...BAKHRESummary(controller)
                else if (int.parse(Get.parameters['trnsType']!) ==
                    TrnsType.WZPDCE.index)
                  ...WZPDCESummary(controller)
                else if (int.parse(Get.parameters['trnsType']!) ==
                    TrnsType.WASADE.index)
                  ...WASASummary(controller)
                else if (int.parse(Get.parameters['trnsType']!) ==
                    TrnsType.WASAKE.index)
                  ...WASASummary(controller)
                else if (int.parse(Get.parameters['trnsType']!) ==
                    TrnsType.JALGE.index)
                  ...JALGESummary(controller)
                else if (int.parse(Get.parameters['trnsType']!) ==
                    TrnsType.KGDCL.index)
                  ...KGDCLSummary(controller)
                else if (int.parse(Get.parameters['trnsType']!) ==
                    TrnsType.PASGE.index)
                  ...PASGESummary(controller)
                else if (int.parse(Get.parameters['trnsType']!) ==
                    TrnsType.LNTXE.index)
                  ...LNTXESummary(controller),
              ],
            ),
          ),
        ),
        SpaceVerticalMedium(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            RichText(
              text: TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: "${'bill_status'.tr}: ",
                    style: RichTextNormaStyle,
                  ),
                  TextSpan(
                    text: 'Unpaid',
                    style: TextStyle(
                      fontWeight: FontWeight.w400,
                      color: ErrorColor,
                    ),
                  ),
                ],
              ),
            ),
            RichText(
              text: TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: "${'due_amount'.tr}: ",
                    style: RichTextNormaStyle,
                  ),
                  TextSpan(
                    text: "৳ ${controller.amountTextController.text}",
                    style: TextStyle(
                      fontWeight: FontWeight.w400,
                      color: ErrorColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget nidSummaryInfo(TrnsController controller) {
    return CardWrap(
      cardWidth: double.maxFinite,
      color: COLOR_INPUT_TEXT_BACKGROUND,
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "nid_number".tr +
                  ": ${controller.nidNumberTextController.text ?? ""}",
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
            ),
            Text(
              "correction_type".tr +
                  ": ${controller.selectedCorrectionType!.description}",
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
            ),
            Text(
              "notification_number".tr +
                  ": ${controller.recipientPhoneNumberController.text ?? ""}",
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
            ),
            Text(
              "amount".tr + ": ৳${controller.amountTextController.text ?? ""}",
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
            ),
          ],
        ),
      ),
    );
  }

  Widget REBPostPaidSummaryInfo(TrnsController controller) {
    // String billingDate =
    //     "${AppConstants.Months[int.parse(controller.billingMonthController.text.substring(4, 6)) - 1]} ${controller.billingMonthController.text.substring(0, 4)}";
    String billingMonth = controller.rebpostpaidfetchmodal!.date!
        .split("/")
        .elementAt(1)
        .trim();
    String billingYear = controller.rebpostpaidfetchmodal!.date!
        .split("/")
        .last
        .trim();

    return Column(
      children: [
        CardWrap(
          cardWidth: double.maxFinite,
          color: COLOR_INPUT_TEXT_BACKGROUND,
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "sms_account_number".tr +
                      ": ${controller.customerNumberController.text ?? ""}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                Text(
                  "bill_month".tr + ": ${controller.rebpostpaidfetchmodal!.billMonth ?? ""}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                Text(
                  "bill_year".tr + ": ${controller.rebpostpaidfetchmodal!.billYear ?? ""}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                Text(
                  "due_date".tr + ": ${controller.rebpostpaidfetchmodal!.date ?? ""}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
              ],
            ),
          ),
        ),
        SpaceVerticalMedium(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            RichText(
              text: TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: "${'bill_status'.tr}: ",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  TextSpan(
                    text: 'Unpaid',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: ErrorColor,
                    ),
                  ),
                ],
              ),
            ),
            RichText(
              text: TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: "${'due_amount_2'.tr}: ",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  TextSpan(
                    text: "৳ ${controller.rebpostpaidfetchmodal!.billAmount}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: ErrorColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget BPDBPRSummaryInfo(TrnsController controller) {
    return Column(
      children: [
        CardWrap(
          cardWidth: double.maxFinite,
          color: COLOR_INPUT_TEXT_BACKGROUND,
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "customer_name".tr +
                      ": ${controller.bpdbprFetchModel!.customerName ?? ""}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                Text(
                  "meter_number".tr +
                      ": ${controller.customerNumberController.text ?? ""}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                Text(
                  "bill_amount".tr +
                      ": ${controller.bpdbprFetchModel!.billAmount ?? ""}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget getSummaryInfo(controller) {
    Widget contents = SizedBox.shrink();
    if ((int.parse(Get.parameters['trnsType']!) == TrnsType.NIDFees.index)) {
      contents = nidSummaryInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.DPDCPostPaid.index)) {
      contents = DPDCPostPaidSummaryInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.DPDCPrePaid.index)) {
      contents = DPDCPrePaidSummaryInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.Institution.index)) {
      // contents = InstitutionSummaryInfo(controller);
      contents = DynamicInstitutionSummaryInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.DESCOPrePaid.index)) {
      contents = DESCOPreSummaryInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.DESCOPostPaid.index)) {
      contents = DESCOPostPaidSummaryInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.NESCOPrepaid.index)) {
      contents = DESCOPreSummaryInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.NESCOPostpaid.index)) {
      contents = DESCOPostPaidSummaryInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
            TrnsType.WASADE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.WASAKE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.BAKHRE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.WZPDCE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.JALGE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.KGDCL.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.PASGE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.LNTXE.index)) {
      print(int.parse(Get.parameters['trnsType']!));
      contents = EkPaySummaryInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.REBPostpaid.index)) {
      contents = REBPostPaidSummaryInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.BPDBPR.index)) {
      contents = BPDBPRSummaryInfo(controller);
    }
    return contents;
  }

  String getSummaryHeadText() {
    int type = int.parse(Get.parameters['trnsType']!);
    if (type == TrnsType.NIDFees.index) {
      return "billing_information".tr;
    } else if (type == TrnsType.DPDCPostPaid.index) {
      return "postpaid_billing_information".tr;
    } else if (type == TrnsType.DESCOPrePaid.index) {
      return "prepaid_billing_breakdown".tr;
    } else if (type == TrnsType.DESCOPostPaid.index) {
      return "postpaid_billing_information".tr;
    } else if (type == TrnsType.NESCOPrepaid.index) {
      return "prepaid_billing_breakdown".tr;
    } else if (type == TrnsType.NESCOPostpaid.index) {
      return "postpaid_billing_information".tr;
    } else if (type == TrnsType.REBPostpaid.index) {
      return "postpaid_billing_information".tr;
    }
    return "billing_information".tr;
  }

  void sufficientBalanceCheck(String code) {
    TrnsController controller = Get.find<TrnsController>();
    controller.isNextLoading = true;
    controller.update();
    controller
        .fetchFeesAndCharges(code)
        .then((response) {
          controller.isNextLoading = false;
          controller.update();

          if (response.statusCode == 200) {
            feesAndCharges = new FeesAndChargesModel.fromJson(response.body);
            if (feesAndCharges.HasSufficientBalance!) {
              Get.toNamed(
                RouteHelper.getTrnsSubmitScreen(
                  int.parse(Get.parameters['trnsType']!),
                ),
              );
            } else {
              showSnackBar(
                message: "insufficient_funds".tr,
                type: SnackbarType.Failed.index,
              );
            }
          } else if (response.statusCode != 406 && response.statusCode != 409) {
            showSnackBar(
              message: getResponseMessage(response),
              type: SnackbarType.Failed.index,
            );
          }
        })
        .catchError((error) {
          controller.isNextLoading = false;
          controller.update();
          showSnackBar(
            message: 'something_went_wrong'.tr,
            type: SnackbarType.Failed.index,
          );
          print(error);
        });
  }

  Future<void> onNext() async {
    TrnsController controller = Get.find<TrnsController>();
    if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.DESCOPostPaid.index)) {
      sufficientBalanceCheck('DESCO');
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.NESCOPrepaid.index)) {
      sufficientBalanceCheck('NESPR');
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.NESCOPostpaid.index)) {
      sufficientBalanceCheck('NESCO');
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.DESCOPrePaid.index)) {
      sufficientBalanceCheck('DESPR');
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.DPDCPostPaid.index)) {
      controller.getFeesAndCommision("DPDCPO", "8801622873320");
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.DPDCPrePaid.index)) {
      controller.getFeesAndCommision("DPDCPR", "8801300000000");
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.REBPostpaid.index)) {
      controller.amountTextController.text =
          controller.rebpostpaidfetchmodal!.billAmount!;
      controller.getFeesAndCommision("REBPOPayment", "8801300000000");
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.NIDFees.index)) {
      sufficientBalanceCheck('NID');
    } else if ((int.parse(Get.parameters['trnsType']!) ==
                TrnsType.WASADE.index ||
            int.parse(Get.parameters['trnsType']!) == TrnsType.WASAKE.index ||
            int.parse(Get.parameters['trnsType']!) == TrnsType.BAKHRE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.WZPDCE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.JALGE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.KGDCL.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.PASGE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.LNTXE.index)) {
      sufficientBalanceCheck(
        TrnsType.values[int.parse(Get.parameters["trnsType"]!)]
            .toString()
            .split('.')
            .last,
      );
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.BPDBPR.index)) {
      // controller.getFeesAndCommision('BPDBPR', '8801622873320');
      Get.toNamed(
        RouteHelper.getTrnsSubmitScreen(int.parse(Get.parameters['trnsType']!)),
      );
    } else if (int.parse(Get.parameters['trnsType']!) ==
        TrnsType.Institution.index) {
      await controller.instituteFlowDirection(
        code: controller.selectedCompany!.code,
      );
    } else {
      Get.toNamed(
        RouteHelper.getTrnsSubmitScreen(int.parse(Get.parameters['trnsType']!)),
      );
    }
  }

  void fetchNidCharges() {
    TrnsController controller = Get.find<TrnsController>();
    controller.isLoading = true;
    controller.getNidCharges().then((response) {
      controller.amountTextController.text = response.body['Amount'] != null
          ? response.body['Amount'].toString()
          : '';
      controller.isLoading = false;
      controller.update();
    });
  }

  /// Set footer button text.
  String setFooterButtonText() {
    if (int.parse(Get.parameters['trnsType']!) == TrnsType.Institution.index) {
      return "next_step".tr;
    }
    return 'pay_bill'.tr;
  }

  bool isUiReady = true;
  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<TrnsController>(
        initState: (_) async {
          TrnsController controller = Get.find<TrnsController>();

          controller.billBreakdown = '';
          if (int.parse(Get.parameters['trnsType']!) ==
              TrnsType.DESCOPrePaid.index) {
            controller.isLoading = true;

            controller.fetchDescoPrepaidConfirmationBreakdown();
          } else if (int.parse(Get.parameters['trnsType']!) ==
              TrnsType.NESCOPrepaid.index) {
            controller.isLoading = true;
            controller.fetchNescoPrepaidConfirmationBreakdown();
          } else if (int.parse(Get.parameters['trnsType']!) ==
              TrnsType.NIDFees.index) {
            fetchNidCharges();
          } else {
            controller.isLoading = false;
          }
        },
        builder: (controller) {
          return Scaffold(
            bottomNavigationBar: BottomWidget(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    bottom: SizeConfig.screenHeight! * FooterTextPadding,
                  ),
                  child: controller.isNextLoading
                      ? Container(
                          child: Center(child: CircularProgressIndicator()),
                        )
                      : FooterButton(
                          title: setFooterButtonText(),
                          onPress: controller.isLoading ? null : () => onNext(),
                        ),
                ),
              ],
            ),
            appBar: CustomAppBar(
              title: getTrnsAppBarTitle(
                transactionType: int.parse(Get.parameters['trnsType']!),
                overWriteTitle: controller.companyAppBarTitle(),
              ),
            ),
            body: controller.isLoading
                ? Container(child: Center(child: CircularProgressIndicator()))
                : SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: AppLeftPadding,
                        right: AppRightPadding,
                        top: 30,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          getHeaderInfo(controller),
                          SpaceVerticalMedium(),
                          Text(
                            getSummaryHeadText(),
                            style: TextStyle(
                              fontSize: Dimensions.FONT_SIZE_DEFAULT,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          SpaceVerticalMedium(),
                          Container(height: .2, color: SubTextColor),
                          SpaceVerticalMedium(),
                          getSummaryInfo(controller),
                        ],
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

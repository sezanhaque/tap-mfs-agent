import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/trns_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/util/dimensions.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/card.dart';
import 'package:mfs_agent/view/commonComponents/custom_app_bar.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/screens/transactions/trns_helper.dart';

class TrnsInfoConfirmScreen extends StatelessWidget {
  List<Widget> companyHeaderInfo(TrnsController controller) => [
        Text(
          "to".tr + ': ',
          style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
        ),
        SpaceHorizontalMedium(),
        Expanded(
          child: Text(
            controller.selectedCompany.description,
            style: TextStyle(color: SubTextColor),
          ),
        ),
        SpaceHorizontalMedium(),
        Container(
          child: Image.network(controller.selectedCompany.iconSource,
              height: 40, width: 40, fit: BoxFit.contain),
        ),
      ];
  List<Widget> nidHeaderInfo() => [
        Text(
          "nid_fees".tr,
          style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_DEFAULT, color: SubTextColor),
        ),
        Container(
            child: SvgPicture.asset(
          ImageConstants.nidSvg,
          height: 23,
          fit: BoxFit.fitHeight,
          color: PrimaryColor,
        )),
      ];

  Widget getHeaderInfo(controller) {
    List<Widget> contents = [SizedBox.shrink()];
    if ((int.parse(Get.parameters['trnsType']) == TrnsType.NIDFees.index)) {
      contents = nidHeaderInfo();
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DPDCPostPaid.index)) {
      contents = companyHeaderInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DESCOPrePaid.index)) {
      contents = companyHeaderInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DESCOPostPaid.index)) {
      contents = companyHeaderInfo(controller);
    }
    return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: contents);
  }

  Widget DPDCPostPaidSummaryInfo(TrnsController controller) {
    String billingDate =
        "${AppConstants.Months[int.parse(controller.billingMonthController.text.substring(4, 6)) - 1]} ${controller.billingMonthController.text.substring(0, 4)}";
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
                  "location_code".tr +
                      ": ${controller.locationCodeController.text}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                Text(
                  "bill_month".tr + ": ${billingDate}",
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
                      text: 'Bill Status: ',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.black)),
                  TextSpan(
                      text: 'Unpaid',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: ErrorColor)),
                ],
              ),
            ),
            RichText(
              text: TextSpan(
                children: <TextSpan>[
                  TextSpan(
                      text: 'Due Amount: ',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.black)),
                  TextSpan(
                      text: "৳ ${controller.amountTextController.text}",
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: ErrorColor)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget DESCOPreSummaryInfo(TrnsController controller) {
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
                      color: PrimaryColor),
                ),
                Text(
                  "energy_cost".tr +
                      ": ${controller.locationCodeController.text}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                Text(
                  "charges".tr + ": ${controller.locationCodeController.text}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                Text(
                  "demand_charge".tr +
                      ": ${controller.locationCodeController.text}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                Text(
                  "meter_rent".tr +
                      ": ${controller.locationCodeController.text}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                Text(
                  "vat".tr + ": ${controller.locationCodeController.text}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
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
                Text(
                  "bill_number".tr +
                      ": ${controller.customerNumberController.text}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                Text(
                  "meter_no".tr +
                      " ${controller.customerNumberController.text}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                Text(
                  "bill_due".tr + ": ৳${controller.amountTextController.text}",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                Text(
                  "last_date_of_payment".tr + ": 11/12/2021",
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
                      text: 'Bill Status: ',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.black)),
                  TextSpan(
                      text: 'Unpaid',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: ErrorColor)),
                ],
              ),
            ),
            RichText(
              text: TextSpan(
                children: <TextSpan>[
                  TextSpan(
                      text: 'Due Amount: ',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.black)),
                  TextSpan(
                      text: "৳ ${controller.amountTextController.text}",
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: ErrorColor)),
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
                  ": ${controller.selectedCorrectionType.description}",
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
            ),
            Text(
              "notification_number".tr +
                  ": ${controller.recipientPhoneNumberController.text ?? ""}",
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
            ),
          ],
        ),
      ),
    );
  }

  Widget getSummaryInfo(controller) {
    Widget contents = SizedBox.shrink();
    if ((int.parse(Get.parameters['trnsType']) == TrnsType.NIDFees.index)) {
      contents = nidSummaryInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DPDCPostPaid.index)) {
      contents = DPDCPostPaidSummaryInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DESCOPrePaid.index)) {
      contents = DESCOPreSummaryInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DESCOPostPaid.index)) {
      contents = DESCOPostPaidSummaryInfo(controller);
    }
    return contents;
  }

  String getSummaryHeadText() {
    int type = int.parse(Get.parameters['trnsType']);
    if (type == TrnsType.NIDFees.index) {
      return "billing_information".tr;
    } else if (type == TrnsType.DPDCPostPaid.index) {
      return "postpaid_billing_information".tr;
    } else if (type == TrnsType.DESCOPrePaid.index) {
      return "prepaid_billing_breakdown".tr;
    } else if (type == TrnsType.DESCOPostPaid.index) {
      return "postpaid_billing_information".tr;
    }
    return "billing_information".tr;
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(child: GetBuilder<TrnsController>(builder: (controller) {
      return Scaffold(
        bottomNavigationBar: BottomWidget(
          children: [
            Padding(
              padding: EdgeInsets.only(
                  bottom: SizeConfig.screenHeight * FooterTextPadding),
              child: FooterButton(
                title: 'pay_bill'.tr,
                onPress: () {
                  Get.toNamed(RouteHelper.getTrnsSubmitScreen(
                      int.parse(Get.parameters['trnsType'])));
                },
              ),
            ),
          ],
        ),
        appBar: CustomAppBar(
            title: getTrnsAppBarTitle(
                transactionType: int.parse(Get.parameters['trnsType']),
                overWriteTitle: controller.selectedCompany != null
                    ? controller.selectedCompany.description
                    : '')),
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(
                left: AppLeftPadding, right: AppRightPadding, top: 30),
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
                      fontWeight: FontWeight.bold),
                ),
                SpaceVerticalMedium(),
                Container(
                  height: .2,
                  color: SubTextColor,
                ),
                SpaceVerticalMedium(),
                getSummaryInfo(controller)
              ],
            ),
          ),
        ),
      );
    }));
  }
}

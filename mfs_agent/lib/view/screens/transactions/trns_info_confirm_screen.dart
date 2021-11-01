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
import 'package:mfs_agent/view/commonComponents/custom_snackbar.dart';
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
    if (controller.descoBreakdown == '') return SizedBox.shrink();
    int idx = controller.descoBreakdown.indexOf(":");
    List parts = [
      controller.descoBreakdown.substring(0, idx).trim(),
      controller.descoBreakdown.substring(idx + 1).trim()
    ][1]
        .split(';');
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
                ...parts.map(
                  (e) => Text(
                    e.trim(),
                    style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                  ),
                )
                // Text(
                //   "energy_cost".tr +
                //       ": ${controller.locationCodeController.text}",
                //   style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                // ),
                // Text(
                //   "charges".tr + ": ${controller.locationCodeController.text}",
                //   style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                // ),
                // Text(
                //   "demand_charge".tr +
                //       ": ${controller.locationCodeController.text}",
                //   style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                // ),
                // Text(
                //   "meter_rent".tr +
                //       ": ${controller.locationCodeController.text}",
                //   style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                // ),
                // Text(
                //   "vat".tr + ": ${controller.locationCodeController.text}",
                //   style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                // ),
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

  Future<void> onNext() async {
    TrnsController controller = Get.find<TrnsController>();
    if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DESCOPostPaid.index)) {
      controller.isNextLoading = true;
      controller.update();
      await controller.checkBalanceAndFetchCharges(setLoading: false);
      controller.isNextLoading = false;
      controller.update();
      if (controller.walletBanance >=
          (double.parse(controller.amountTextController.text) -
              controller.chargeAmount)) {
        Get.toNamed(RouteHelper.getTrnsSubmitScreen(
            int.parse(Get.parameters['trnsType'])));
      } else {
        showSnackBar(
            message: 'Insufficient Balance', type: SnackbarType.Failed.index);
      }
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.DESCOPrePaid.index)) {
      controller.isNextLoading = true;
      controller.update();
      await controller.checkBalanceAndFetchCharges();
      controller.isNextLoading = false;
      controller.update();
      if (controller.walletBanance >=
          (double.parse(controller.amountTextController.text) -
              controller.chargeAmount)) {
        Get.toNamed(RouteHelper.getTrnsSubmitScreen(
            int.parse(Get.parameters['trnsType'])));
      } else {
        showSnackBar(
            message: 'Insufficient Balance', type: SnackbarType.Failed.index);
      }
    } else if ((int.parse(Get.parameters['trnsType']) ==
        TrnsType.NIDFees.index)) {
      controller.isNextLoading = true;
      controller.update();
      await controller.checkBalanceAndFetchCharges(setLoading: false);
      controller.isNextLoading = false;
      controller.update();
      if (controller.walletBanance >=
          (double.parse(controller.amountTextController.text != ''
                  ? controller.amountTextController.text
                  : '0.0') -
              controller.chargeAmount)) {
        Get.toNamed(RouteHelper.getTrnsSubmitScreen(
            int.parse(Get.parameters['trnsType'])));
      } else {
        showSnackBar(
            message: 'Insufficient Balance', type: SnackbarType.Failed.index);
      }
    } else {
      Get.toNamed(RouteHelper.getTrnsSubmitScreen(
          int.parse(Get.parameters['trnsType'])));
    }
  }

  bool isUiReady = true;
  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
        child: GetBuilder<TrnsController>(initState: (_) async {
      TrnsController controller = Get.find<TrnsController>();
      controller.descoBreakdown = '';
      if (int.parse(Get.parameters['trnsType']) ==
          TrnsType.DESCOPrePaid.index) {
        controller.isLoading = true;

        controller.fetchDescoPrepaidConfirmationBreakdown();
      } else {
        controller.isLoading = false;
      }
    }, builder: (controller) {
      return Scaffold(
        bottomNavigationBar: BottomWidget(
          children: [
            Padding(
              padding: EdgeInsets.only(
                  bottom: SizeConfig.screenHeight * FooterTextPadding),
              child: controller.isNextLoading
                  ? Container(
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    )
                  : FooterButton(
                      title: 'pay_bill'.tr,
                      onPress: controller.isLoading ? null : () => onNext()),
            ),
          ],
        ),
        appBar: CustomAppBar(
            title: getTrnsAppBarTitle(
                transactionType: int.parse(Get.parameters['trnsType']),
                overWriteTitle: controller.companyAppBarTitle())),
        body: controller.isLoading
            ? Container(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            : SingleChildScrollView(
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

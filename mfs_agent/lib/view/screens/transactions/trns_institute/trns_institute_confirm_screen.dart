import 'package:agentapp/controller/institute_controller.dart';
import 'package:agentapp/controller/trns_controller.dart';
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
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class TrnsInstituteConfirmScreen extends StatelessWidget {
  FeesAndChargesModel feesAndCharges = new FeesAndChargesModel();
  InstituteController controller = Get.find<InstituteController>();

  Widget getHeaderInfo(InstituteController controller) {
    return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            "to".tr + ': ',
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
          ),
          SpaceHorizontalMedium(),
          Expanded(
            child: Text(
              controller.selectedInstitute.name,
              style: TextStyle(color: SubTextColor),
            ),
          ),
          SpaceHorizontalMedium(),
          Container(
            child: Image.network(controller.selectedInstitute.logo,
                height: 40, width: 40, fit: BoxFit.contain),
          ),
        ]);
  }

  String companyAppBarTitle() {
    return controller.selectedInstitute != null
        ? controller.selectedInstitute?.name
        : '';
  }

  /// Function to populate dynamic widget from api response
  Widget dynamicInstitutionSummaryInfo(InstituteController controller) {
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
                  controller.institutePreviewPaymentModel.payload),
              // Generate from here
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
                      text: "${'due_amount'.tr}: ",
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.black)),
                  TextSpan(
                      text:
                          "৳ ${controller.institutePreviewPaymentModel.billAmount}",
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

  List<Widget> generateDynamicWidgets(List<Payload> payload) {
    return payload
        .where((item) => item.key != "hasCustomAmount")
        .map<Widget>((item) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          children: [
            Expanded(
              flex: 1,
              child: Text(
                item.label,
                style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
              ),
            ),
            Expanded(
              flex: 1,
              child: Text(
                ": " + item.value,
                style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  Future<void> onNext() async {
    // TrnsController controller = Get.find<TrnsController>();
    // await controller.initializeInstitutePayment(
    //     code: controller.selectedCompany.code);
  }

  bool isUiReady = true;
  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
        child: GetBuilder<InstituteController>(
            initState: (_) async {},
            builder: (controller) {
              return Scaffold(
                bottomNavigationBar: BottomWidget(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(
                          bottom: SizeConfig.screenHeight * FooterTextPadding),
                      child: controller.isLoading.value
                          ? Container(
                              child: Center(
                                child: CircularProgressIndicator(),
                              ),
                            )
                          : FooterButton(
                              title: 'pay_bill'.tr,
                              onPress: controller.isLoading.value
                                  ? null
                                  : () => onNext()),
                    ),
                  ],
                ),
                appBar: CustomAppBar(
                    title: getTrnsAppBarTitle(
                        transactionType: TrnsType.Institution.index,
                        overWriteTitle: companyAppBarTitle())),
                body: controller.isLoading.value
                    ? Container(
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      )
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
                              getHeaderInfo(controller),
                              SpaceVerticalMedium(),
                              Text(
                                "billing_information".tr,
                                style: TextStyle(
                                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                    fontWeight: FontWeight.w400),
                              ),
                              SpaceVerticalMedium(),
                              Container(
                                height: .2,
                                color: SubTextColor,
                              ),
                              SpaceVerticalMedium(),
                              dynamicInstitutionSummaryInfo(controller)
                            ],
                          ),
                        ),
                      ),
              );
            }));
  }
}

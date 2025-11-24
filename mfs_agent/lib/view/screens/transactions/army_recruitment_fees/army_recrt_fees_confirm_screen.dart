import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../controller/army_recrt_fees_controller.dart';
import '../../../../helper/colors_utils.dart';
import '../../../../helper/size_config.dart';
import '../../../../helper/ui_utils.dart';
import '../../../../models/army_recruitment_fees/get_bill/response/army_recrt_get_bill_data_response_model.dart';
import '../../../../util/dimensions.dart';
import '../../../commonComponents/bottom_widget.dart';
import '../../../commonComponents/card.dart';
import '../../../commonComponents/custom_app_bar.dart';
import '../../../commonComponents/footer_button.dart';
import '../../../commonComponents/transaction_common_widgets.dart';

class ArmyRecrtFeesConfirmScreen extends StatefulWidget {
  const ArmyRecrtFeesConfirmScreen({super.key});

  @override
  ArmyRecrtFeesConfirmScreenState createState() =>
      ArmyRecrtFeesConfirmScreenState();
}

class ArmyRecrtFeesConfirmScreenState
    extends State<ArmyRecrtFeesConfirmScreen> {
  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return SafeArea(
      child: GetBuilder<ArmyRecrtFeesController>(
        builder: (controller) => Scaffold(
          appBar: CustomAppBar(title: 'recruitment'.tr),
          body: Padding(
            padding: EdgeInsets.only(
              left: AppLeftPadding,
              right: AppRightPadding,
              top: AppTopPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                serviceHeaderInfo(
                  title: controller.selectedArmyRecrtFees.circularName ?? 'N/A',
                  imageUrl: controller.selectedArmyRecrtFees.logo ?? '',
                ),
                SpaceVerticalMedium(),
                SingleChildScrollView(
                  physics: BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "billing_information".tr,
                        style: TextStyle(
                          fontSize: Dimensions.FONT_SIZE_DEFAULT,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      SpaceVerticalMedium(),
                      horizontalLine(),
                      SpaceVerticalMedium(),
                      Obx(() {
                        if (controller.isLoading.value) {
                          return SizedBox(
                            height: MediaQuery.sizeOf(context).height * 0.5,
                            child: Center(child: CircularProgressIndicator()),
                          );
                        } else {
                          return Column(
                            children: [
                              summaryInfo(controller.billDetails!),
                              SpaceVerticalMedium(),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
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
                                          text: 'unpaid'.tr,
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
                                              "৳ ${controller.billDetails?.amountToPay ?? '0.00'}",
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
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: BottomWidget(
            children: [
              Padding(
                padding: EdgeInsets.only(
                  bottom: SizeConfig.screenHeight! * FooterTextPadding,
                ),
                child: Obx(() {
                  return controller.isButtonLoading.value
                      ? Center(child: CircularProgressIndicator())
                      : FooterButton(
                          title: "confirm_pay".tr,
                          onPress: () async =>
                              controller.sufficientBalanceCheck(),
                        );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget summaryInfo(ArmyRecrtGetBillDataResponseModel billDetails) {
    return CardWrap(
      cardWidth: double.maxFinite,
      color: COLOR_INPUT_TEXT_BACKGROUND,
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            infoBlock(label: "applicant_name".tr, value: billDetails.fullName),
            infoBlock(label: "fathers_name".tr, value: billDetails.fatherName),
            infoBlock(
              label: "application_code".tr,
              value: billDetails.applicationCode,
            ),
            infoBlock(
              label: "circular_name".tr,
              value: billDetails.circularName,
            ),
            infoBlock(label: "post_name".tr, value: billDetails.postName),
            infoBlock(
              label: "fee_amount".tr,
              value: "৳ ${billDetails.amountToPay.toString()}",
            ),
          ],
        ),
      ),
    );
  }

  Widget infoBlock({required String label, String? value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 1,
            child: Text(
              label,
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
                    value ?? 'N/A',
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
}

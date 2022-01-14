import 'package:agentapp/controller/trns_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/card.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/header_underlined.dart';
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class REBPrepaidReceipt extends StatelessWidget {
  // REBPrepaidScreen({Key key}) : super(key: key);
  var demoData = {
    "organizationName": "Polli Bidyut",
    "meterNumber": "123400000011",
    "customerName": "Rafsan Ameen",
    "billAmount": "1",
    "paymentDate": "Mon Jan 10 08:34:18 BDT 2022",
    "tapAccountNumber": "01812345238",
    "transactionId": "REBPRU6ELUA1Y8W52714902",
    "chargeAmount": "5",
    "token": "1094-8679-9843-0460-8259",
    "sequenceNumber": "29"
  };

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return SafeArea(
      child: GetBuilder<TrnsController>(
        initState: (_) async {
          TrnsController controller = Get.find<TrnsController>();
          // controller.isLoading = false;
        },
        builder: (controller) {
          return Scaffold(
            appBar: CustomAppBar(
              title: 'REBPrepaid'.tr,
            ),
            //bottomNavigationBar: BottomNavBar(),
            body: Container(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.only(
                      left: AppLeftPadding, right: AppRightPadding, top: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HeaderUnderlined(
                          title: "billing_information".tr,
                          textColor: COLOR_INPUT_TEXT),
                      SpaceVerticalSmall(),
                      CardWrap(
                        cardWidth: (SizeConfig.screenWidth - 40),
                        color: COLOR_INPUT_TEXT_BACKGROUND,
                        child: Padding(
                          padding: const EdgeInsets.only(
                              top: 10.0, bottom: 10.0, left: 10.0, right: 50.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              /// Details
                              Container(
                                // color: Colors.red,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "organization_name".tr,
                                      style: TextStyle(
                                          fontSize:
                                              Dimensions.FONT_SIZE_DEFAULT,
                                          color: PrimaryColor),
                                    ),
                                    Text(
                                      "meter_number".tr,
                                      style: TextStyle(
                                          fontSize:
                                              Dimensions.FONT_SIZE_DEFAULT,
                                          color: PrimaryColor),
                                    ),
                                    Text(
                                      "customer_name".tr,
                                      style: TextStyle(
                                          fontSize:
                                              Dimensions.FONT_SIZE_DEFAULT,
                                          color: PrimaryColor),
                                    ),
                                    Text(
                                      "bill_amount".tr,
                                      style: TextStyle(
                                          fontSize:
                                              Dimensions.FONT_SIZE_DEFAULT,
                                          color: PrimaryColor),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                // color: Colors.blue,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      demoData['organizationName'],
                                      style: TextStyle(
                                          fontSize:
                                              Dimensions.FONT_SIZE_DEFAULT,
                                          color: SubTextColor),
                                    ),
                                    Text(
                                      demoData['meterNumber'],
                                      style: TextStyle(
                                          fontSize:
                                              Dimensions.FONT_SIZE_DEFAULT,
                                          color: SubTextColor),
                                    ),
                                    Text(
                                      demoData['customerName'],
                                      style: TextStyle(
                                          fontSize:
                                              Dimensions.FONT_SIZE_DEFAULT,
                                          color: SubTextColor),
                                    ),
                                    Text(
                                      "BDT " + demoData['billAmount'],
                                      style: TextStyle(
                                          fontSize:
                                              Dimensions.FONT_SIZE_DEFAULT,
                                          color: SubTextColor),
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                      SpaceVerticalSmall(),
                      HeaderUnderlined(
                          title: "payment_information".tr,
                          textColor: COLOR_INPUT_TEXT),
                      SpaceVerticalSmall(),
                      CardWrap(
                        cardWidth: (SizeConfig.screenWidth - 40),
                        color: COLOR_INPUT_TEXT_BACKGROUND,
                        child: Padding(
                          padding: const EdgeInsets.only(
                              top: 10.0, bottom: 10.0, left: 5.0, right: 5.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              /// Details
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "payment_date".tr,
                                    style: TextStyle(
                                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                        color: PrimaryColor),
                                  ),
                                  Text(
                                    "tap_account_number".tr,
                                    style: TextStyle(
                                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                        color: PrimaryColor),
                                  ),
                                  Text(
                                    "transaction_id".tr,
                                    style: TextStyle(
                                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                        color: PrimaryColor),
                                  ),
                                  Text(
                                    "token".tr,
                                    style: TextStyle(
                                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                        color: PrimaryColor),
                                  ),
                                  Text(
                                    "sequence_number".tr,
                                    style: TextStyle(
                                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                        color: PrimaryColor),
                                  ),
                                ],
                              ),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    demoData['paymentDate'],
                                    style: TextStyle(
                                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                        color: SubTextColor),
                                  ),
                                  Text(
                                    demoData['tapAccountNumber'],
                                    style: TextStyle(
                                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                        color: SubTextColor),
                                  ),
                                  Text(
                                    demoData['transactionId'],
                                    style: TextStyle(
                                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                        color: SubTextColor),
                                  ),
                                  Text(
                                    demoData['token'],
                                    style: TextStyle(
                                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                        color: SubTextColor),
                                  ),
                                  Text(
                                    demoData['sequenceNumber'],
                                    style: TextStyle(
                                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                        color: SubTextColor),
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

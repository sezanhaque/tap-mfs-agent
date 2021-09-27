import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:mfs_agent/controller/customer_onboarding_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/commonComponents/title_text.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class CustomerRegCircularSuccessScreen extends StatelessWidget {
  final String message;
  final String buttonTitle;
  final String fromPage;

  CustomerRegCircularSuccessScreen({
    @required this.message,
    @required this.buttonTitle,
    @required this.fromPage,
  });

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<CustomerOnboardingController>(
        builder: (controller) {
          return Scaffold(
            resizeToAvoidBottomInset: false,
            bottomNavigationBar: BottomWidget(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                      bottom: SizeConfig.screenHeight * FooterTextPadding),
                  child: FooterButton(
                    title: buttonTitle,
                    onPress: () {
                      Get.toNamed(
                        RouteHelper.getCustomerRegFirstStepCompleteRoute(
                            AppConstants.REG_E_KYC),
                      );
                    },
                  ),
                ),
              ],
            ),
            body: SingleChildScrollView(
              child: Container(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: AppLeftPadding,
                    right: AppRightPadding,
                    top: 20,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Row(
                      //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      //   crossAxisAlignment: CrossAxisAlignment.center,
                      //   children: [
                      //     CustomIconButton(
                      //       icon: Icons.arrow_back,
                      //       onPressed: () {
                      //         Navigator.pop(context);
                      //       },
                      //     ),
                      //   ],
                      // ),
                      SizedBox(
                        height: 60,
                      ),
                      Center(
                        child: CircularPercentIndicator(
                          //circular progress indicator
                          radius: 300.0,
                          //radius for circle
                          lineWidth: 10.0,
                          //width of circle line
                          animation: false,
                          //animate when it shows progress indicator first
                          percent: 100 / 100,
                          //vercentage value: 0.6 for 60% (60/100 = 0.6)
                          center: Image.asset(
                            ImageConstants.done,
                            width: 100,
                            color: PrimaryColor,
                            height: 100,
                            fit: BoxFit.fill,
                          ),
                          //center text, you can set Icon as well
                          backgroundColor: Colors.grey.withOpacity(.3),
                          //backround of progress bar
                          circularStrokeCap: CircularStrokeCap.round,
                          //corner shape of progress bar at start/end
                          progressColor: PrimaryColor, //progress bar color
                        ),
                      ),
                      SizedBox(
                        height: 40,
                      ),
                      TitleText(
                        text: message,
                        fontSize: 18,
                        textAlign: TextAlign.center,
                        //fontWeight: FontWeight.bold,
                      )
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

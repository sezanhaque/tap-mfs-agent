import 'package:agentapp/controller/sign_in_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/bottom_widget.dart';
import 'package:agentapp/view/commonComponents/custom_icon_button.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:agentapp/view/commonComponents/title_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class RegCircularSuccessScreen extends StatelessWidget {
  final String? message;
  final String? buttonTitle;
  final String? fromPage;
  final String? userPin;

  RegCircularSuccessScreen({
    required this.message,
    required this.buttonTitle,
    required this.fromPage,
    required this.userPin,
  });

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<SignInController>(
        builder: (controller) {
          return Scaffold(
            resizeToAvoidBottomInset: false,
            bottomNavigationBar: BottomWidget(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                      bottom: SizeConfig.screenHeight! * FooterTextPadding),
                  child: FooterButton(
                    title: buttonTitle,
                    onPress: () {
                      if (AppConstants.FROM_REG_SECOND_STEP == fromPage)
                        Get.toNamed(RouteHelper.getNidInfoRoute());
                    },
                  ),
                ),
              ],
            ),
            body: PopScope(
              onPopInvokedWithResult: (didPop, result) => () async {
                if (didPop) {
                  return;
                }
              },
              child: SingleChildScrollView(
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            CustomIconButton(
                              icon: Icons.arrow_back,
                              onPressed: () {
                                //Get.back();
                              },
                            ),
                          ],
                        ),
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
            ),
          );
        },
      ),
    );
  }
}

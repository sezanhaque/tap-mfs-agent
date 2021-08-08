import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:mfs_agent/controller/registration_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/screens/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/screens/commonComponents/footer_button.dart';
import 'package:mfs_agent/util/images.dart';
import 'package:mfs_agent/view/screens/commonComponents/custom_icon_button.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class RegFirstStepComplete extends StatelessWidget {
  const RegFirstStepComplete({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    //80% of screen width
    double c_width = MediaQuery.of(context).size.width * 0.8;

    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<RegistrationController>(builder: (controller) {
        return Scaffold(
          bottomNavigationBar: BottomWidget(
            children: [
              Padding(
                padding: EdgeInsets.only(
                    bottom: SizeConfig.screenHeight * FooterTextPadding),
                child: !controller.isLoading
                    ? FooterButton(
                        title: 'next_step'.tr,
                        onPress: () {
                          Get.toNamed(RouteHelper.getInfoExtractRoute());
                          /*userStatusController
                              .validateOtp(
                                  getOtp(),
                                  userStatusController.otpReferenceId,
                                  userStatusController.mobileNumber.value)
                              .then((status) async {
                            if (status.isSuccess) {
                              Get.toNamed(
                                  RouteHelper.getTermsConditionsRoute());
                            } else {
                              showCustomSnackBar(status.message);
                            }
                          });*/
                        },
                      )
                    : Center(
                        child: SizedBox(
                        width: 10,
                        height: 10,
                      )),
              ),
            ],
          ),
          body: Container(
            child: Padding(
              padding: EdgeInsets.only(
                left: AppLeftPadding,
                right: AppRightPadding,
                top: 20,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomIconButton(
                    icon: Icons.arrow_back,
                  ),
                  SizedBox(
                    height: 100,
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
                        Images.done,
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
                    height: 20,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 20,
                      ),
                      Container(
                        width: c_width,
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          'agent_creation_success_msg'.tr,
                          maxLines: 2,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w300,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(
                        width: 20,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

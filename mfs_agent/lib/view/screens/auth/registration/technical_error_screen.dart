import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/commonComponents/title_text.dart';

class TechnicalErrorScreen extends StatelessWidget {
  String message;
  String buttonTitle;
  String fromPage;

  TechnicalErrorScreen({
    @required this.message,
    @required this.buttonTitle,
    @required this.fromPage,
  });

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        bottomNavigationBar: BottomWidget(
          children: [
            Padding(
              padding: EdgeInsets.only(
                  bottom: SizeConfig.screenHeight * FooterTextPadding),
              child: FooterButton(
                title: buttonTitle,
                onPress: () {
                  if (fromPage == AppConstants.FROM_REG_FIRST_STEP)
                    Get.offNamed(RouteHelper.getPinInputForRegRoute());
                  else if (fromPage == AppConstants.FROM_REG_SECOND_STEP) {
                    Get.offNamedUntil(
                      RouteHelper.getRegNidCameraRoute(
                        AppConstants.REG_IMAGE_TYPE_NID_FRONT,
                      ),
                      (route) => false,
                    );
                  } else if (fromPage ==
                      AppConstants.FROM_CUSTOMER_REG_FIRST_STEP)
                    Get.offNamed(
                      RouteHelper.getCustomerRegPinInputRoute(),
                    );
                  else if (fromPage ==
                      AppConstants.FROM_CUSTOMER_REG_SECOND_STEP) {
                    Get.offNamedUntil(
                      RouteHelper.getCustomerRegNidCameraRoute(
                        AppConstants.REG_IMAGE_TYPE_NID_FRONT,
                      ),
                          (route) => false,
                    );
                  } else if (fromPage ==
                      AppConstants.FROM_CUSTOMER_REG_PAPER_KYC) {
                    Get.back();
                  } else
                    Get.back();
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CustomIconButton(
                        icon: Icons.arrow_back,
                        onPressed: () {
                          Get.back();
                        },
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 60,
                  ),
                  IconButton(
                    //splashRadius: 50,
                    iconSize: 350,
                    padding: EdgeInsets.zero,
                    alignment: Alignment.bottomCenter,
                    icon: Icon(
                      ///Icons.check_circle_outline,
                      Icons.error_outline_rounded,
                      size: 350,
                    ),
                    color: ErrorColor,
                    disabledColor: ErrorColor,
                    onPressed: () {},
                  ),
                  // CustomIconButton(
                  //   icon: Icons.error_outline_outlined,
                  //   alignment: Alignment.bottomCenter,
                  //   color: ErrorColor,
                  //   size: 400,
                  // ),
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
  }
}

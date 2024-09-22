import 'package:agentapp/controller/registration_controller.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/view/commonComponents/bottom_widget.dart';
import 'package:agentapp/view/commonComponents/custom_icon_button.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:agentapp/view/commonComponents/title_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RegSecondStepFinalScreen extends StatelessWidget {
  RegSecondStepFinalScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<RegistrationController>(
        builder: (regController) {
          return Scaffold(
            resizeToAvoidBottomInset: false,
            bottomNavigationBar: !regController.isLoading
                ? BottomWidget(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                            bottom:
                                SizeConfig.screenHeight! * FooterTextPadding),
                        child: FooterButton(
                          title: 'complete_registration'.tr,
                          onPress: () {
                            //todo start the third step
                            Get.offAllNamed(RouteHelper.getSignInRoute(
                              regController.getUserMobileNumber(),
                            ));
                          },
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                            bottom:
                                SizeConfig.screenHeight! * FooterTextPadding),
                        child: FooterButton(
                          title: 'sign_in'.tr,
                          onPress: () {
                            Get.offAllNamed(RouteHelper.getSignInRoute(
                              regController.getUserMobileNumber(),
                            ));
                          },
                        ),
                      ),
                    ],
                  )
                : SizedBox(
                    height: 30,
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
                    mainAxisAlignment: MainAxisAlignment.start,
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
                        height: 20,
                      ),
                      Container(
                        height: getProportionateScreenHeight(250),
                        //width: getProportionateScreenHeight(350),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                          image: DecorationImage(
                            image: AssetImage(""),
                            fit: BoxFit.fitHeight,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      TitleText(
                        text: 'is_this_perfect'.tr,
                        fontSize: 22,
                        textAlign: TextAlign.center,
                        fontWeight: FontWeight.bold,
                      ),
                      SizedBox(height: 20),
                      TitleText(
                        text: 'is_this_perfect_msg'.tr,
                        fontSize: 14,
                        textAlign: TextAlign.center,
                        fontWeight: FontWeight.normal,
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

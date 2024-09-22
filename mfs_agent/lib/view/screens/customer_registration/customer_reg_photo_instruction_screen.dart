import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/view/commonComponents/bottom_widget.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:agentapp/view/commonComponents/title_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomerRegPhotoInstructionScreen extends StatelessWidget {
  CustomerRegPhotoInstructionScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'customer_registration'.tr,
          showLeadingIcon: false,
          actionButtons: [],
        ),
        resizeToAvoidBottomInset: false,
        bottomNavigationBar: BottomWidget(
          children: [
            Padding(
              padding: EdgeInsets.only(
                  bottom: SizeConfig.screenHeight! * FooterTextPadding),
              child: FooterButton(
                title: 'capture_photo'.tr,
                onPress: () {
                  Get.offNamed(
                    RouteHelper.getCustomerRegPhotoCameraRoute(),
                  );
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
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 20,
                    ),
                    TitleText(
                      text: 'capture_photo'.tr,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    SizedBox(
                      height: 40,
                    ),
                    Container(
                      height: getProportionateScreenHeight(240),
                      //width: getProportionateScreenHeight(200),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        image: DecorationImage(
                            image: AssetImage('assets/image/selfie.png'),
                            fit: BoxFit.scaleDown),
                      ),
                    ),
                    SizedBox(
                      height: 40,
                    ),
                    TitleText(
                      text: 'put_face_inside_frame'.tr,
                      fontSize: 22,
                      textAlign: TextAlign.center,
                      fontWeight: FontWeight.bold,
                    ),
                    SizedBox(
                      height: 20,
                    ),
                    TitleText(
                      text: 'good_lighting'.tr,
                      fontSize: 18,
                      textAlign: TextAlign.center,
                      color: SubTextColor,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

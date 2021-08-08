import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/view/screens/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/screens/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/title_text.dart';

class RegistrationNid extends StatelessWidget {
  RegistrationNid({Key key}) : super(key: key);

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
                title: 'ছবি তুলুন',
                onPress: () {
                  Get.toNamed(
                    RouteHelper.getTechnicalErrorRoute(
                      'nid_info_extraction_failed_message'.tr,
                      'capture_nid_again'.tr,
                      'reg_second_step',
                    ),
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
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CustomIconButton(
                        icon: Icons.arrow_back,
                      ),
                      TitleText(
                        text: 'Step 1/5',
                      )
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  TitleText(
                    text: 'Capture Your NID Card',
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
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
                          image: AssetImage('assets/image/nid_card.png'),
                          fit: BoxFit.scaleDown),
                    ),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  TitleText(
                    text: 'For best result, have your ID on Flat Surface',
                    fontSize: 22,
                    textAlign: TextAlign.center,
                    fontWeight: FontWeight.bold,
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

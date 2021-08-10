import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/registration_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/view/screens/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/screens/commonComponents/custom_raised_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/title_text.dart';

class NidInfoComplete extends StatelessWidget {
  NidInfoComplete({Key key}) : super(key: key);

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
                title: 'রেজিস্ট্রেশনের বাকি ধাপ',
                onPress: () {
                  var mobileNumber = Get.find<RegistrationController>().getUserMobileNumber();
                  Get.offAllNamed(RouteHelper.getSignInRoute(mobileNumber));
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomRaisedButton(text: 'English'),
                  SizedBox(
                    height: 100,
                  ),
                  Container(
                      //color: BtnDisableColor,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(20)),
                        color: BtnDisableColor,
                      ),
                      child: Padding(
                        padding:
                            EdgeInsets.symmetric(vertical: 30, horizontal: 20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              height: getProportionateScreenHeight(70),
                              width: getProportionateScreenHeight(60),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius:
                                    BorderRadius.all(Radius.circular(10)),
                                image: DecorationImage(
                                    image:
                                        AssetImage('assets/image/tap_logo.png'),
                                    fit: BoxFit.scaleDown),
                              ),
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            TitleText(
                              text:
                                  'ধন্যবাদ! \nআপনার E-KYC এর জন্য প্রয়োজনীয় তথ্য সঠিকভাবে প্রদানের জন্য',
                              textAlign: TextAlign.center,
                              fontSize: 18,
                              color: kPrimaryColor,
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            TitleText(
                              text:
                                  'আপনার প্রদানকৃত সকল তথ্য অতিদ্রুত যাচাই করা হবে।  যাচাই প্রক্রিয়ার ফলাফল আপনাকে মেসেজ করে জানিয়ে দেওয়া হবে।',
                              textAlign: TextAlign.center,
                              fontSize: 14,
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            TitleText(
                              text:
                                  'রেজিস্ট্রেশন সম্পূর্ণ করার জন্য বাকি প্রয়োজনীয় \nতথ্য প্রদানের জন্য অনুরোধ করা হল। ',
                              textAlign: TextAlign.center,
                              fontSize: 14,
                            ),
                            SizedBox(
                              height: 50,
                            ),
                          ],
                        ),
                      )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

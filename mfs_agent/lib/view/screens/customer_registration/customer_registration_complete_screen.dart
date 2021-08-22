import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/registration_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/screens/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/screens/commonComponents/custom_raised_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/icon_text.dart';
import 'package:mfs_agent/view/screens/commonComponents/title_text.dart';

class CustomerRegistrationCompleteScreen extends StatelessWidget {
  CustomerRegistrationCompleteScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<RegistrationController>(
        builder: (regController) {
          return Scaffold(
            resizeToAvoidBottomInset: false,
            bottomNavigationBar: BottomWidget(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                      bottom: SizeConfig.screenHeight * FooterTextPadding),
                  child: FooterButton(
                    title: 'কাস্টমার রেজিস্ট্রেশন শেষ করুন',
                    onPress: () {},
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                      bottom: SizeConfig.screenHeight * FooterTextPadding),
                  child: FooterButton(
                    title: 'হোম',
                    textColor: PrimaryColor,
                    color: Colors.white,
                    onPress: () {},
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
                      CustomRaisedButton(text: 'language_toggle'.tr),
                      SizedBox(
                        height: 40,
                      ),
                      Container(
                        //color: BtnDisableColor,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                          color: BtnDisableColor,
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                              vertical: 30, horizontal: 20),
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
                                          AssetImage(ImageConstants.logo_tap),
                                      fit: BoxFit.scaleDown),
                                ),
                              ),
                              SizedBox(
                                height: 10,
                              ),
                              TitleText(
                                text:
                                    'অভিনন্দন! গ্রাহকের অ্যাকাউন্ট\n সফলভাবে তৈরি হয়েছে',
                                textAlign: TextAlign.center,
                                fontSize: 18,
                                color: kPrimaryColor,
                              ),
                              SizedBox(
                                height: 10,
                              ),
                              TitleText(
                                text:
                                    ' রেজিস্ট্রেশন সম্পূর্ণ করার জন্য গ্রাহককে নিচের উল্লেখিত তথ্য প্রদানের জন্য অনুরোধ করুন। গ্রাহক চাইলে আপনার নিকট হতে কিংবা প্লে-ষ্টোর থেকে কাস্টমার অ্যাপ ডাউনলোড করে নিচের উল্লেখিত তথ্য প্রদান করতে পারে।',
                                textAlign: TextAlign.center,
                                fontSize: 14,
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              Padding(
                                padding: EdgeInsets.only(left: 40),
                                child: Column(
                                  children: [
                                    IconText(
                                      image: 'assets/image/nid.png',
                                      message: 'NID কার্ড এর ডিজিটাল কপি',
                                    ),
                                    SizedBox(
                                      height: 20,
                                    ),
                                    IconText(
                                      image: 'assets/image/photo.png',
                                      message: 'গ্রাহকের ডিজিটাল ছবি',
                                    ),
                                  ],
                                ),
                              ),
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

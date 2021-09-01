import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/registration_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/custom_raised_button.dart';
import 'package:mfs_agent/view/commonComponents/custom_snackbar.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/commonComponents/icon_text.dart';
import 'package:mfs_agent/view/commonComponents/title_text.dart';

class RegistrationCompleteScreen extends StatelessWidget {
  RegistrationCompleteScreen({Key key}) : super(key: key);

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
                    title: 'sign_in'.tr,
                    onPress: () async {
                      bool _isSuccess = await regController.uploadData();
                      if (_isSuccess) {
                        Get.offAllNamed(
                          RouteHelper.getSignInRoute(
                              regController.getUserMobileNumber()),
                        );
                      }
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
                                    'অভিনন্দন! রেজিস্ট্রেশন এর জন্য প্রয়োজনীয় সকল তথ্য সফলভাবে প্রদান করার জন্য।',
                                textAlign: TextAlign.center,
                                fontSize: 18,
                                color: kPrimaryColor,
                              ),
                              SizedBox(
                                height: 10,
                              ),
                              TitleText(
                                text:
                                    'আপনার প্রদানকৃত সকল তথ্য অতিদ্রুত যাচাই করা হবে।  যাচাই প্রক্রিয়ার পর আপনাকে অ্যাপে লগইন করার পিন নাম্বার মেসেজ করা হবে।',
                                textAlign: TextAlign.center,
                                fontSize: 14,
                              ),
                              SizedBox(
                                height: 10,
                              ),
                              TitleText(
                                text:
                                    'এছাড়া আমাদের রিপ্রেসেন্টেটিভ  আপনার  সাথে  যোগাযোগ করে আপনার এজেন্ট পয়েন্ট পরিদর্শনে যাবে।  দয়া করে নিচের কাগজপত্র আপনার এজেন্ট পয়েন্টে রেডি করে রাখবেন।',
                                textAlign: TextAlign.center,
                                fontSize: 14,
                              ),
                              SizedBox(
                                height: 50,
                              ),
                              Padding(
                                padding: EdgeInsets.only(left: 40),
                                child: Column(
                                  children: [
                                    IconText(
                                      image: 'assets/image/nid.png',
                                      message: 'জাতীয় পরিচয়পত্রের ফটোকপি',
                                    ),
                                    SizedBox(
                                      height: 20,
                                    ),
                                    IconText(
                                      image: 'assets/image/photo.png',
                                      message: 'এক কপি পাসপোর্ট সাইজ ছবি',
                                    ),
                                    SizedBox(
                                      height: 20,
                                    ),
                                    IconText(
                                      image: 'assets/image/trade.png',
                                      message: 'ট্রেড লাইসেন্স এর ফটোকপি',
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 20,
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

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

class CustomerRegistrationSecondStepCompleteScreen extends StatelessWidget {
  CustomerRegistrationSecondStepCompleteScreen({Key key}) : super(key: key);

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
                Column(
                  children: [
                    Icon(
                      Icons.home,
                      size: 50,
                      color: kPrimaryColor,
                    ),
                    Text(
                      'হোম',
                      style: TextStyle(color: kPrimaryColor, fontSize: 20),
                    ),
                  ],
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
                                    'অভিনন্দন!\n নতুন গ্রাহকের রেজিস্ট্রেশন সফলভাবে\n সম্পন্ন হয়েছে।',
                                textAlign: TextAlign.center,
                                fontSize: 18,
                                color: kPrimaryColor,
                              ),
                              SizedBox(
                                height: 10,
                              ),
                              Padding(
                                padding: const EdgeInsets.all(20.0),
                                child: TitleText(
                                  text:
                                      'গ্রাহকের প্রদানকৃত NID কার্ড এর তথ্য এবং ছবি যাচাই করা হবে। যাচাই প্রক্রিয়া চলাকালীন সময়ে গ্রাহক চাইলে অ্যাপ ব্যাবহার করতে  পারবে। এ জন্য গ্রাহককে প্লে ষ্টোর থেকে কাস্টমার অ্যাপটি নামিয়ে নিতে হবে।',
                                  textAlign: TextAlign.center,
                                  fontSize: 14,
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

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/customer_onboading_controller.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/common_appbar.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/commonComponents/shadowed_dropdown_field.dart';
import 'package:mfs_agent/view/commonComponents/shadowed_text_field.dart';

class CustomerRegOtherInfoScreen extends StatelessWidget {
  const CustomerRegOtherInfoScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<CustomerOnboardingController>(
        builder: (onboardController) {
          return Scaffold(
            appBar: CommonAppBar(
              text: 'কাস্টমার রেজিস্ট্রেশন',
            ),
            resizeToAvoidBottomInset: false,
            bottomNavigationBar: BottomWidget(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                      bottom: SizeConfig.screenHeight * FooterTextPadding),
                  child: Column(
                    children: [
                      FooterButton(
                        title: 'পরবর্তী ধাপ',
                        onPress: () {
                          Get.toNamed(RouteHelper.getCustomerRegPinInputRoute());
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            body: SingleChildScrollView(
              child: Container(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 20,
                    ),
                    Padding(
                      padding: EdgeInsets.only(
                        left: AppLeftPadding,
                        right: AppRightPadding,
                      ),
                      child: Column(
                        children: [
                          Text(
                            'অন্যান্য ইনফরমেশন',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w300,
                              //color: SubTextColor,
                            ),
                          ),
                          SizedBox(
                            height: 15,
                          ),
                          ShadowedTextField(
                            hintText: 'নাম',
                            keyboardType: TextInputType.name,
                            onChange: (value) {
                              onboardController.name = value;
                            },
                          ),
                          SizedBox(
                            height: 15,
                          ),
                          ShadowedDropDownField(
                            value: onboardController.gender,
                            list: onboardController.getGenderList(),
                            hintText: 'লিঙ্গ',
                            keyboardType: TextInputType.name,
                            onChange: (value) {
                              onboardController.gender = value;
                            },
                          ),
                          SizedBox(
                            height: 15,
                          ),
                          ShadowedTextField(
                            hintText: 'পেশা',
                            keyboardType: TextInputType.name,
                            onChange: (value) {
                              onboardController.occupation = value;
                            },
                          ),
                          SizedBox(
                            height: 15,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

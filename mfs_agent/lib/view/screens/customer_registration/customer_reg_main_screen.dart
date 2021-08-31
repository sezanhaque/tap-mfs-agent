import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/view/commonComponents/common_appbar.dart';
import 'package:mfs_agent/view/commonComponents/title_text.dart';

class CustomerRegistartionMainScreen extends StatelessWidget {
  const CustomerRegistartionMainScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: Scaffold(
        appBar: CommonAppBar(
          text: 'কাস্টমার রেজিস্ট্রেশন',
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
                      TitleText(
                        text:
                            'গ্রাহকের প্রয়োজন অনুযায়ী নিচের অপশন থেকে যে কোন একটি অপশন সিলেক্ট করুন।',
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      InkWell(
                        onTap: () {
                          Get.toNamed(RouteHelper.getCustomerRegMobileNumberRoute());
                        },
                        child: Ink(
                          //height: 50,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: BtnDisableColor,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: kPrimaryColor),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 15, horizontal: 15),
                            child: Row(
                              children: [
                                //Icon(Icons.pages),
                                SvgPicture.asset(
                                    'assets/icons/ic_tap_limit.svg'),
                                SizedBox(
                                  width: 8,
                                ),
                                TitleText(
                                  text: 'ই-KYC',
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 15,
                      ),
                      InkWell(
                        onTap: () {},
                        child: Ink(
                          //height: 50,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: BtnDisableColor,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: kPrimaryColor),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 15, horizontal: 15),
                            child: Row(
                              children: [
                                //Icon(Icons.pages),
                                SvgPicture.asset(
                                    'assets/icons/ic_tap_limit.svg'),
                                SizedBox(
                                  width: 8,
                                ),
                                TitleText(
                                  text: 'পেপার KYC',
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

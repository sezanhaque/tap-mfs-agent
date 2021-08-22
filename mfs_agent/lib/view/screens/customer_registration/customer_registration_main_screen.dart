import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/screens/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/title_text.dart';

class CustomerRegistartionMainScreen extends StatelessWidget {
  const CustomerRegistartionMainScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: Scaffold(
        body: SingleChildScrollView(
          child: Container(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    left: AppLeftPadding,
                    right: AppRightPadding,
                    top: 20,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          CustomIconButton(
                            icon: Icons.arrow_back,
                            color: PrimaryColor,
                          ),
                          TitleText(
                            text: 'কাস্টমার রেজিস্ট্রেশন',
                            fontSize: 20,
                            color: SubTextColor,
                          ),
                        ],
                      ),
                      CustomIconButton(
                        icon: Icons.home,
                        color: PrimaryColor,
                        alignment: Alignment.centerRight,
                      ),
                    ],
                  ),
                ),
                Container(
                  height: .2,
                  color: SubTextColor,
                ),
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
                      Container(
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
                              SvgPicture.asset('assets/icons/ic_tap_limit.svg'),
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
                      SizedBox(
                        height: 15,
                      ),
                      Container(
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
                              SvgPicture.asset('assets/icons/ic_tap_limit.svg'),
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

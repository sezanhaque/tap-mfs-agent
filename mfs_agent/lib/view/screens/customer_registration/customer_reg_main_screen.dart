import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/app_constants.dart';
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
          text: 'customer_reg'.tr,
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
                        text: 'select_any_option_below'.tr,
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      InkWell(
                        onTap: () {
                          Get.toNamed(
                            RouteHelper.getCustomerRegMobileNumberRoute(
                                AppConstants.REG_E_KYC),
                          );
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
                                  text: 'E_KYC'.tr,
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
                        onTap: () {
                          Get.toNamed(
                            RouteHelper.getCustomerRegMobileNumberRoute(
                                AppConstants.REG_PAPER_KYC),
                          );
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
                                  text: 'paper_KYC'.tr,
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

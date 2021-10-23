import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/customer_onboarding_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/util/dimensions.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/custom_icon_button.dart';

void showOperatorSelectorForCustomerOnboarding() {
  Get.bottomSheet(
    Container(
      margin: const EdgeInsets.symmetric(vertical: 20.0),
      padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
      height: 200.0,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'select_mobile_operator'.tr,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w300),
              ),
              CustomIconButton(
                icon: Icons.clear,
                alignment: Alignment.center,
                color: ErrorColor,
                onPressed: () {
                  Get.back();
                },
              ),
            ],
          ),
          SizedBox(height: 20.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              InkWell(
                child: Container(
                  height: 75,
                  width: 75,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: RadiusColor,
                        blurRadius: 5,
                        spreadRadius: .2,
                      ),
                    ],
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                    image: DecorationImage(
                      image: AssetImage(ImageConstants.logo_grameen),
                      fit: BoxFit.scaleDown,
                    ),
                  ),
                ),
                onTap: () {
                  Get.find<CustomerOnboardingController>().mno = "GrameenPhone";
                  //todo goto next step
                  Get.back();
                },
              ),
              InkWell(
                child: Container(
                  height: 75,
                  width: 75,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: RadiusColor,
                        blurRadius: 5,
                        spreadRadius: .2,
                      ),
                    ],
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                    image: DecorationImage(
                      image: AssetImage(ImageConstants.logo_robi),
                      fit: BoxFit.scaleDown,
                    ),
                  ),
                ),
                onTap: () {
                  Get.find<CustomerOnboardingController>().mno = "Robi";
                  //todo goto next step
                  Get.back();
                },
              ),
              InkWell(
                child: Container(
                  height: 75,
                  width: 75,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: RadiusColor,
                        blurRadius: 5,
                        spreadRadius: .2,
                      ),
                    ],
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                    image: DecorationImage(
                      image: AssetImage(ImageConstants.logo_banglalink),
                      fit: BoxFit.scaleDown,
                    ),
                  ),
                ),
                onTap: () {
                  Get.find<CustomerOnboardingController>().mno = "BanglaLink";
                  //todo goto next step
                  Get.back();
                },
              ),
              InkWell(
                child: Container(
                  height: 75,
                  width: 75,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: RadiusColor,
                        blurRadius: 5,
                        spreadRadius: .2,
                      ),
                    ],
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                    image: DecorationImage(
                      image: AssetImage(ImageConstants.logo_teletalk),
                      fit: BoxFit.scaleDown,
                    ),
                  ),
                ),
                onTap: () {
                  Get.find<CustomerOnboardingController>().mno = "Teletalk";

                  //todo goto next step
                  Get.back();
                },
              ),
            ],
          ),
        ],
      ),
    ),
    backgroundColor: Colors.white,
    isDismissible: false,
    shape: RoundedRectangleBorder(
      side: BorderSide.none,
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(20),
        topRight: Radius.circular(20),
        bottomLeft: Radius.zero,
        bottomRight: Radius.zero,
      ),
    ),
    enableDrag: false,
  );
}

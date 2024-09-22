import 'package:agentapp/controller/customer_onboarding_controller.dart';
import 'package:agentapp/controller/user_status_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/custom_icon_button.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void showOperatorSelectorBottomSheet(
  UserStatusController? userStatusController,
  CustomerOnboardingController? customerOnboardingController,
) {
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
          SizedBox(height: 30.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              InkWell(
                child: Container(
                  height: 60,
                  width: 60,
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
                  setMnoAndCallOtpApi(
                    userStatusController,
                    customerOnboardingController,
                    "GrameenPhone",
                  );
                },
              ),
              InkWell(
                child: Container(
                  height: 60,
                  width: 60,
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
                  setMnoAndCallOtpApi(
                    userStatusController,
                    customerOnboardingController,
                    "Robi",
                  );
                },
              ),
              InkWell(
                child: Container(
                  height: 60,
                  width: 60,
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
                      image: AssetImage(ImageConstants.logo_airtel),
                      fit: BoxFit.scaleDown,
                    ),
                  ),
                ),
                onTap: () {
                  setMnoAndCallOtpApi(
                    userStatusController,
                    customerOnboardingController,
                    "Airtel",
                  );
                },
              ),
              InkWell(
                child: Container(
                  height: 60,
                  width: 60,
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
                  setMnoAndCallOtpApi(
                    userStatusController,
                    customerOnboardingController,
                    "Banglalink",
                  );
                },
              ),
              InkWell(
                child: Container(
                  height: 60,
                  width: 60,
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
                  setMnoAndCallOtpApi(
                    userStatusController,
                    customerOnboardingController,
                    "Teletalk",
                  );
                },
              ),
            ],
          )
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

void setMnoAndCallOtpApi(
  UserStatusController? userStatusController,
  CustomerOnboardingController? custOnboardingController,
  String mno,
) {
  if (userStatusController != null) {
    userStatusController.mno = mno;
    // Navigator.pop(Get.overlayContext);
    // Get.toNamed(RouteHelper.getPinInputRoute());
    Get.offAndToNamed(RouteHelper.getPinInputRoute());

    // userStatusController.generateOtp().then(
    //   (status) async {
    //     if (status.isSuccess) {
    //       Get.back();
    //       Get.toNamed(RouteHelper.getOtpInputRoute());
    //     } else {
    //       showCustomSnackBar(status.message);
    //     }
    //   },
    // );
  }

  if (custOnboardingController != null) {
    custOnboardingController.mno = mno;
    // Get.toNamed(RouteHelper.getPinInputRoute());
    // Get.offAndToNamed(RouteHelper.getPinInputRoute());
    custOnboardingController
        .generateOtp(AppConstants.getDeviceTypeString())
        .then(
      (status) async {
        if (status.isSuccess) {
          Get.back();
          Get.toNamed(RouteHelper.getCustomerRegOtpInputRoute());
        } else {
          showCustomSnackBar(status.message);
        }
      },
    );
  }
}

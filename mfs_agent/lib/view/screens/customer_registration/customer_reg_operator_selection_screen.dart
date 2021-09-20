import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/customer_onboarding_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/models/static_data.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/commonComponents/custom_snackbar.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';

class CustomerRegOperatorSelectionScreen extends StatefulWidget {
  final String regType;

  CustomerRegOperatorSelectionScreen(this.regType, {Key key}) : super(key: key);

  @override
  _CustomerRegOperatorSelectionScreenState createState() =>
      _CustomerRegOperatorSelectionScreenState();
}

class _CustomerRegOperatorSelectionScreenState
    extends State<CustomerRegOperatorSelectionScreen> {
  Color borderColor = RadiusColor;
  String selectedMnoKey = '0';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        bottomNavigationBar: BottomWidget(
          children: [
            GetBuilder<CustomerOnboardingController>(
                builder: (custOnboardController) {
              return Padding(
                padding: EdgeInsets.only(
                    bottom: SizeConfig.screenHeight * FooterTextPadding),
                child: !custOnboardController.isLoading
                    ? FooterButton(
                        title: 'next_step'.tr,
                        onPress: selectedMnoKey == '0'
                            ? null
                            : () {
                                custOnboardController
                                    .generateOtp(
                                        AppConstants.getDeviceTypeString())
                                    .then((status) async {
                                  if (status.isSuccess) {
                                    Get.toNamed(
                                      RouteHelper.getCustomerRegOtpInputRoute(
                                        widget.regType,
                                      ),
                                    );
                                  } else {
                                    showCustomSnackBar(status.message);
                                  }
                                });
                              },
                      )
                    : Center(child: CircularProgressIndicator()),
              );
            }),
          ],
        ),
        body: Container(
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
                CustomIconButton(
                  icon: Icons.arrow_back,
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
                SizedBox(
                  height: 20,
                ),
                Text(
                  'select_mobile_operator'.tr,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w300),
                ),
                SizedBox(
                  height: 20,
                ),
                Wrap(
                    spacing: 30.0,
                    runSpacing: 20.0,
                    alignment: WrapAlignment.start,
                    direction: Axis.horizontal,
                    children: [
                      for (var item in operators)
                        InkWell(
                          child: Container(
                            height: (SizeConfig.screenWidth -
                                    (AppLeftPadding + AppRightPadding + 60)) /
                                3,
                            width: (SizeConfig.screenWidth -
                                    (AppLeftPadding + AppRightPadding + 60)) /
                                3,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: selectedMnoKey == item.key
                                      ? PrimaryColor
                                      : borderColor, //Colors.black,
                                  blurRadius: 5,
                                  spreadRadius: .2,
                                ),
                              ],
                              borderRadius:
                                  BorderRadius.all(Radius.circular(10)),
                              image: DecorationImage(
                                  image: AssetImage(item.imagePath),
                                  fit: BoxFit.scaleDown),
                            ),
                          ),
                          onTap: () {
                            Get.find<CustomerOnboardingController>().mno =
                                item.name;
                            setState(() {
                              selectedMnoKey = item.key;
                            });
                          },
                        ),
                    ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

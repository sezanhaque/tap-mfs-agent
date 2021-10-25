import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/customer_onboarding_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/commonComponents/shadowed_text_field.dart';
import 'package:mfs_agent/view/commonComponents/title_text.dart';

class CustomerRegNidInfoScreen extends StatelessWidget {
  CustomerRegNidInfoScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<CustomerOnboardingController>(
        builder: (onboardController) {
          return Scaffold(
            resizeToAvoidBottomInset: false,
            bottomNavigationBar: BottomWidget(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                      bottom: SizeConfig.screenHeight * FooterTextPadding),
                  child: Column(
                    children: [
                      FooterButton(
                        title: 'continue_with_this'.tr,
                        onPress: () {
                          if (onboardController.isNomineeInputsValid())
                            Get.offNamed(
                              RouteHelper.getCustomerRegPhotoInstructionRoute(),
                            );
                        },
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      FooterButton(
                        title: 'take_picture_again'.tr,
                        textColor: PrimaryColor,
                        color: Colors.white,
                        onPress: () {
                          Get.offNamed(
                            RouteHelper.getCustomerRegNidCameraRoute(
                              AppConstants.REG_IMAGE_TYPE_NID_FRONT,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            body: WillPopScope(
              onWillPop: () async {
                return false;
              },
              child: SingleChildScrollView(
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            TitleText(
                              textAlign: TextAlign.right,
                              text: 'Step 1/5',
                            )
                          ],
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        Text(
                          'national_id_info'.tr,
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w300,
                              color: SubTextColor),
                        ),
                        SizedBox(
                          height: 15,
                        ),
                        TitleText(
                          text: 'name'.tr,
                          fontSize: 18,
                          color: SubTextColor,
                        ),
                        ShadowedTextField(
                          ctrl: TextEditingController(
                              text: onboardController
                                  .nidInfoModel.applicantNameBen),
                          keyboardType: TextInputType.name,
                          canEdit: false,
                          onChange: (value) {
                            onboardController.nidInfoModel.applicantNameBen =
                                value;
                          },
                        ),

                        // ShadowedTextField(
                        //   ctrl: TextEditingController(text: 'MD. Zahid Hossain'),
                        //   keyboardType: TextInputType.name,
                        //   onChange: null,
                        // ),
                        SizedBox(
                          height: 15,
                        ),
                        TitleText(
                          text: 'nid_number'.tr,
                          fontSize: 18,
                          color: SubTextColor,
                        ),
                        ShadowedTextField(
                          ctrl: TextEditingController(
                              text: onboardController.nidInfoModel.nidNo),
                          keyboardType: TextInputType.name,
                          canEdit: false,
                          onChange: (value) {
                            onboardController.nidInfoModel.nidNo = value;
                          },
                        ),
                        // ShadowedTextField(
                        //   ctrl: TextEditingController(text: '1994269600000130'),
                        //   keyboardType: TextInputType.name,
                        //   onChange: null,
                        // ),
                        SizedBox(
                          height: 15,
                        ),
                        TitleText(
                          text: 'father_name'.tr,
                          fontSize: 18,
                          color: SubTextColor,
                        ),
                        ShadowedTextField(
                          ctrl: TextEditingController(
                              text: onboardController.nidInfoModel.fatherName),
                          keyboardType: TextInputType.name,
                          canEdit: false,
                          onChange: (value) {
                            onboardController.nidInfoModel.fatherName = value;
                          },
                        ),

                        // ShadowedTextField(
                        //   ctrl: TextEditingController(text: 'MD. Zahid Hossain'),
                        //   keyboardType: TextInputType.name,
                        //   onChange: null,
                        // ),
                        SizedBox(
                          height: 15,
                        ),
                        TitleText(
                          text: 'mother_name'.tr,
                          fontSize: 18,
                          color: SubTextColor,
                        ),
                        ShadowedTextField(
                          ctrl: TextEditingController(
                              text: onboardController.nidInfoModel.motherName),
                          keyboardType: TextInputType.name,
                          canEdit: false,
                          onChange: (value) {
                            onboardController.nidInfoModel.motherName = value;
                          },
                        ),

                        // ShadowedTextField(
                        //   ctrl: TextEditingController(text: '1994269600000130'),
                        //   keyboardType: TextInputType.name,
                        //   onChange: null,
                        // ),
                        SizedBox(
                          height: 15,
                        ),
                        TitleText(
                          text: 'spouse_name'.tr,
                          fontSize: 18,
                          color: SubTextColor,
                        ),
                        ShadowedTextField(
                          ctrl: TextEditingController(
                              text: onboardController.nidInfoModel.spouseName),
                          keyboardType: TextInputType.name,
                          canEdit: false,
                          onChange: (value) {
                            onboardController.nidInfoModel.spouseName = value;
                          },
                        ),

                        // ShadowedTextField(
                        //   ctrl: TextEditingController(text: 'Samia Haque'),
                        //   keyboardType: TextInputType.name,
                        //   onChange: null,
                        // ),
                        SizedBox(
                          height: 15,
                        ),
                        TitleText(
                          text: 'birth_date'.tr,
                          fontSize: 18,
                          color: SubTextColor,
                        ),
                        ShadowedTextField(
                          ctrl: TextEditingController(
                              text: onboardController.nidInfoModel.dob),
                          keyboardType: TextInputType.name,
                          canEdit: false,
                          onChange: (value) {
                            onboardController.nidInfoModel.dob = value;
                          },
                        ),

                        // ShadowedTextField(
                        //   ctrl: TextEditingController(text: '22/11/21'),
                        //   keyboardType: TextInputType.name,
                        //   onChange: null,
                        // ),
                        SizedBox(
                          height: 15,
                        ),
                        TitleText(
                          text: 'permanent_address'.tr,
                          fontSize: 18,
                          color: SubTextColor,
                        ),
                        ShadowedTextField(
                          ctrl: TextEditingController(
                              text: onboardController.nidInfoModel.address),
                          keyboardType: TextInputType.name,
                          canEdit: false,
                          onChange: (value) {
                            onboardController.nidInfoModel.address = value;
                          },
                        ),
                        SizedBox(
                          height: 15,
                        ),
                        TitleText(
                          text: 'nominee_name'.tr,
                          fontSize: 18,
                          color: SubTextColor,
                        ),
                        ShadowedTextField(
                          keyboardType: TextInputType.name,
                          onChange: (value) {
                            onboardController.nominee = value;
                          },
                        ),
                        SizedBox(
                          height: 15,
                        ),
                        TitleText(
                          text: 'relation_with_nominee'.tr,
                          fontSize: 18,
                          color: SubTextColor,
                        ),
                        ShadowedTextField(
                          keyboardType: TextInputType.name,
                          onChange: (value) {
                            onboardController.nomineeRelation = value;
                          },
                        ),
                        SizedBox(
                          height: 15,
                        ),
                      ],
                    ),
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

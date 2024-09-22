import 'package:agentapp/controller/customer_onboarding_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:agentapp/view/commonComponents/shadowed_text_field.dart';
import 'package:agentapp/view/commonComponents/title_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomerRegNidInfoScreen extends StatelessWidget {
  CustomerRegNidInfoScreen({Key? key}) : super(key: key);

  /// Initializing every text editing controller used in this screen
  TextEditingController applicantNameBenEditingController =
      new TextEditingController();
  TextEditingController applicantNameEngEditingController =
      new TextEditingController();
  TextEditingController nidNoEditingController = new TextEditingController();
  TextEditingController fatherNameEditingController =
      new TextEditingController();
  TextEditingController motherNameEditingController =
      new TextEditingController();
  TextEditingController spouseNameEditingController =
      new TextEditingController();
  TextEditingController dobEditingController = new TextEditingController();
  TextEditingController addressEditingController = new TextEditingController();

  /// Setting TextField Value
  void setTextFieldValue() {
    CustomerOnboardingController onboardingController =
        Get.find<CustomerOnboardingController>();

    applicantNameBenEditingController.text =
        onboardingController.nidInfoModel!.applicantNameBen!;
    applicantNameEngEditingController.text =
        onboardingController.nidInfoModel!.applicantNameEng!;
    nidNoEditingController.text = onboardingController.nidInfoModel!.nidNo!;
    fatherNameEditingController.text =
        onboardingController.nidInfoModel!.fatherName!;
    motherNameEditingController.text =
        onboardingController.nidInfoModel!.motherName!;
    spouseNameEditingController.text =
        onboardingController.nidInfoModel!.spouseName!;
    dobEditingController.text = onboardingController.nidInfoModel!.dob!;
    addressEditingController.text = onboardingController.nidInfoModel!.address!;
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<CustomerOnboardingController>(
        initState: (_) {
          setTextFieldValue();
        },
        builder: (onboardController) {
          return Scaffold(
            resizeToAvoidBottomInset: true,
            appBar: CustomAppBar(
              title: 'customer_registration'.tr,
              showLeadingIcon: false,
              actionButtons: [],
            ),
            body: PopScope(
              onPopInvokedWithResult: (didPop, result) => () async {
                if (didPop) {
                  return;
                }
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
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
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
                              text: 'nid_name_bangla'.tr,
                              fontSize: 18,
                              color: SubTextColor,
                            ),

                            ShadowedTextField(
                              ctrl: applicantNameBenEditingController,
                              keyboardType: TextInputType.name,
                              canEdit: true,
                              onChange: (value) {
                                onboardController
                                    .nidInfoModel!.applicantNameBen = value;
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
                              text: 'nid_name_english'.tr,
                              fontSize: 18,
                              color: SubTextColor,
                            ),

                            ShadowedTextField(
                              ctrl: applicantNameEngEditingController,
                              keyboardType: TextInputType.name,
                              canEdit: true,
                              onChange: (value) {
                                onboardController
                                    .nidInfoModel!.applicantNameEng = value;
                              },
                            ),

                            SizedBox(
                              height: 15,
                            ),
                            TitleText(
                              text: 'nid_number'.tr,
                              fontSize: 18,
                              color: SubTextColor,
                            ),

                            ShadowedTextField(
                              ctrl: nidNoEditingController,
                              keyboardType: TextInputType.name,
                              canEdit: false,
                              onChange: (value) {
                                onboardController.nidInfoModel!.nidNo = value;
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
                              ctrl: fatherNameEditingController,
                              keyboardType: TextInputType.name,
                              canEdit: true,
                              onChange: (value) {
                                onboardController.nidInfoModel!.fatherName =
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
                              text: 'mother_name'.tr,
                              fontSize: 18,
                              color: SubTextColor,
                            ),

                            ShadowedTextField(
                              ctrl: motherNameEditingController,
                              keyboardType: TextInputType.name,
                              canEdit: true,
                              onChange: (value) {
                                onboardController.nidInfoModel!.motherName =
                                    value;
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
                              ctrl: spouseNameEditingController,
                              keyboardType: TextInputType.name,
                              canEdit: true,
                              onChange: (value) {
                                onboardController.nidInfoModel!.spouseName =
                                    value;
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
                              ctrl: dobEditingController,
                              keyboardType: TextInputType.name,
                              canEdit: false,
                              onChange: (value) {
                                onboardController.nidInfoModel!.dob = value;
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
                              ctrl: addressEditingController,
                              keyboardType: TextInputType.name,
                              canEdit: true,
                              onChange: (value) {
                                onboardController.nidInfoModel!.address = value;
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
                              height: 20,
                            ),
                          ],
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                              bottom:
                                  SizeConfig.screenHeight! * FooterTextPadding),
                          child: Column(
                            children: [
                              FooterButton(
                                title: 'continue_with_this'.tr,
                                onPress: () {
                                  if (onboardController.isNomineeInputsValid())
                                    Get.offNamed(
                                      RouteHelper
                                          .getCustomerRegPhotoInstructionRoute(),
                                    );
                                },
                              ),
                              SizedBox(
                                height: 15,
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

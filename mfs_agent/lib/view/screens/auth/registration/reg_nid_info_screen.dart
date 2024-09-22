import 'package:agentapp/controller/registration_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/view/commonComponents/bottom_widget.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:agentapp/view/commonComponents/shadowed_text_field.dart';
import 'package:agentapp/view/commonComponents/title_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RegNidInfoScreen extends StatelessWidget {
  RegNidInfoScreen({Key? key}) : super(key: key);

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
                Padding(
                  padding: EdgeInsets.only(
                      bottom: SizeConfig.screenHeight! * FooterTextPadding),
                  child: Column(
                    children: [
                      FooterButton(
                        title: 'continue_with_this'.tr,
                        onPress: () {
                          //Navigator.pushNamed(context, '/take-selfie');
                          Get.toNamed(RouteHelper.getSelfieInstructionRoute());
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
                          Get.offNamedUntil(
                            RouteHelper.getRegNidCameraRoute(
                              AppConstants.REG_IMAGE_TYPE_NID_FRONT,
                            ),
                            (route) => false,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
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
                              text:
                                  regController.nidInfoModel!.applicantNameBen),
                          keyboardType: TextInputType.name,
                          canEdit: false,
                          onChange: (value) {
                            regController.nidInfoModel!.applicantNameBen =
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
                              text: regController.nidInfoModel!.nidNo),
                          keyboardType: TextInputType.name,
                          canEdit: false,
                          onChange: (value) {
                            regController.nidInfoModel!.nidNo = value;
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
                              text: regController.nidInfoModel!.fatherName),
                          keyboardType: TextInputType.name,
                          canEdit: false,
                          onChange: (value) {
                            regController.nidInfoModel!.fatherName = value;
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
                              text: regController.nidInfoModel!.motherName),
                          keyboardType: TextInputType.name,
                          canEdit: false,
                          onChange: (value) {
                            regController.nidInfoModel!.motherName = value;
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
                              text: regController.nidInfoModel!.spouseName),
                          keyboardType: TextInputType.name,
                          canEdit: false,
                          onChange: (value) {
                            regController.nidInfoModel!.spouseName = value;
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
                              text: regController.nidInfoModel!.dob),
                          keyboardType: TextInputType.name,
                          canEdit: false,
                          onChange: (value) {
                            regController.nidInfoModel!.dob = value;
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
                              text: regController.nidInfoModel!.address),
                          keyboardType: TextInputType.name,
                          canEdit: false,
                          onChange: (value) {
                            regController.nidInfoModel!.address = value;
                          },
                        ),

                        // ShadowedTextField(
                        //   ctrl: TextEditingController(
                        //       text: 'House 10, Road 9, Dhanmondi, Dhaka'),
                        //   keyboardType: TextInputType.name,
                        //   onChange: null,
                        // ),
                        // SizedBox(
                        //   height: 15,
                        // ),
                        // TitleText(
                        //   text: 'লিঙ্গ',
                        //   fontSize: 18,
                        //   color: SubTextColor,
                        // ),
                        // Obx(
                        //   () => ShadowedDropDownField(
                        //     hintText: 'Select your gender',
                        //     keyboardType: TextInputType.name,
                        //     onChange: null,
                        //   ),
                        // ),
                        // ShadowedDropDownField(
                        //   hintText: 'Select your gender',
                        //   keyboardType: TextInputType.name,
                        //   onChange: null,
                        // ),
                        // SizedBox(
                        //   height: 15,
                        // ),
                        // TitleText(
                        //   text: 'নমিনির নাম',
                        //   fontSize: 18,
                        //   color: SubTextColor,
                        // ),
                        // Obx(
                        //   () => ShadowedTextField(
                        //     ctrl: TextEditingController(text: ''),
                        //     keyboardType: TextInputType.name,
                        //     onChange: null,
                        //   ),
                        // ),
                        // ShadowedTextField(
                        //   ctrl: TextEditingController(text: ''),
                        //   keyboardType: TextInputType.name,
                        //   onChange: null,
                        // ),
                        // SizedBox(
                        //   height: 15,
                        // ),
                        // TitleText(
                        //   text: 'নমিনির সাথে রিলেশন',
                        //   fontSize: 18,
                        //   color: SubTextColor,
                        // ),
                        // Obx(
                        //   () => ShadowedTextField(
                        //     ctrl: TextEditingController(text: ''),
                        //     keyboardType: TextInputType.name,
                        //     onChange: null,
                        //   ),
                        // ),
                        // ShadowedTextField(
                        //   ctrl: TextEditingController(text: ''),
                        //   keyboardType: TextInputType.name,
                        //   onChange: null,
                        // ),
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

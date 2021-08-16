import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/registration_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/view/screens/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/screens/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/shadowed_text_field.dart';
import 'package:mfs_agent/view/screens/commonComponents/title_text.dart';

class RegNidInfoScreen extends StatelessWidget {
  RegNidInfoScreen({Key key}) : super(key: key);

  //todo work in this screen, show values from the controller nidInfoModel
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
                      bottom: SizeConfig.screenHeight * FooterTextPadding),
                  child: Column(
                    children: [
                      FooterButton(
                        title: 'CONTINUE WITH THIS',
                        onPress: () {
                          //Navigator.pushNamed(context, '/take-selfie');
                          Get.toNamed(RouteHelper.getSelfieInstructionRoute());
                        },
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      FooterButton(
                        title: 'Take PICTURE AGAIN',
                        textColor: PrimaryColor,
                        color: Colors.white,
                        onPress: () {
                          Get.offNamed(RouteHelper.getRegNidCameraRoute(
                              AppConstants.REG_IMAGE_TYPE_NID_FRONT));
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            body: SingleChildScrollView(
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
                        'জাতীয় পরিচয়পত্রের এর তথ্য',
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w300,
                            color: SubTextColor),
                      ),
                      SizedBox(
                        height: 15,
                      ),
                      TitleText(
                        text: 'নাম',
                        fontSize: 18,
                        color: SubTextColor,
                      ),
                      Obx(
                        () => ShadowedTextField(
                          ctrl: TextEditingController(
                              text:
                                  regController.nidInfoModel.applicantNameBen),
                          keyboardType: TextInputType.name,
                          canEdit: false,
                          onChange: (value) {
                            regController.nidInfoModel.applicantNameBen = value;
                          },
                        ),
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
                        text: 'NID নাম্বার',
                        fontSize: 18,
                        color: SubTextColor,
                      ),
                      Obx(
                        () => ShadowedTextField(
                          ctrl: TextEditingController(
                              text: regController.nidInfoModel.nidNo),
                          keyboardType: TextInputType.name,
                          canEdit: false,
                          onChange: (value) {
                            regController.nidInfoModel.nidNo = value;
                          },
                        ),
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
                        text: 'বাবার নাম',
                        fontSize: 18,
                        color: SubTextColor,
                      ),
                      Obx(
                        () => ShadowedTextField(
                          ctrl: TextEditingController(
                              text: regController.nidInfoModel.fatherName),
                          keyboardType: TextInputType.name,
                          canEdit: false,
                          onChange: (value) {
                            regController.nidInfoModel.fatherName = value;
                          },
                        ),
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
                        text: 'মায়ের নাম',
                        fontSize: 18,
                        color: SubTextColor,
                      ),
                      Obx(
                        () => ShadowedTextField(
                          ctrl: TextEditingController(
                              text: regController.nidInfoModel.motherName),
                          keyboardType: TextInputType.name,
                          canEdit: false,
                          onChange: (value) {
                            regController.nidInfoModel.motherName = value;
                          },
                        ),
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
                        text: 'স্বামী/স্ত্রীর নাম',
                        fontSize: 18,
                        color: SubTextColor,
                      ),
                      Obx(
                        () => ShadowedTextField(
                          ctrl: TextEditingController(
                              text: regController.nidInfoModel.spouseName),
                          keyboardType: TextInputType.name,
                          canEdit: false,
                          onChange: (value) {
                            regController.nidInfoModel.spouseName = value;
                          },
                        ),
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
                        text: 'জন্ম তারিখ',
                        fontSize: 18,
                        color: SubTextColor,
                      ),
                      Obx(
                        () => ShadowedTextField(
                          ctrl: TextEditingController(
                              text: regController.nidInfoModel.dob),
                          keyboardType: TextInputType.name,
                          canEdit: false,
                          onChange: (value) {
                            regController.nidInfoModel.dob = value;
                          },
                        ),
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
                        text: 'স্থায়ী ঠিকানা',
                        fontSize: 18,
                        color: SubTextColor,
                      ),
                      Obx(
                        () => ShadowedTextField(
                          ctrl: TextEditingController(
                              text: regController.nidInfoModel.address),
                          keyboardType: TextInputType.name,
                          canEdit: false,
                          onChange: (value) {
                            regController.nidInfoModel.address = value;
                          },
                        ),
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
          );
        },
      ),
    );
  }
}

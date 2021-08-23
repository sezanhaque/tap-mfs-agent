import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/sign_in_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/base/custom_snackbar.dart';
import 'package:mfs_agent/view/screens/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/screens/commonComponents/custom_raised_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/digit_input.dart';
import 'package:mfs_agent/view/screens/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/shadowed_text_field.dart';
import 'package:mfs_agent/view/screens/commonComponents/title_text.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class SignInScreen extends StatefulWidget {
  String userPhoneNumber;

  SignInScreen({
    @required this.userPhoneNumber,
  });

  @override
  _SignInScreenState createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  TextEditingController ctrl0 = new TextEditingController();
  TextEditingController ctrl1 = new TextEditingController();
  TextEditingController ctrl2 = new TextEditingController();
  TextEditingController ctrl3 = new TextEditingController();
  TextEditingController ctrl4 = new TextEditingController();

  FocusNode focusNode0 = new FocusNode();
  FocusNode focusNode1 = new FocusNode();
  FocusNode focusNode2 = new FocusNode();
  FocusNode focusNode3 = new FocusNode();
  FocusNode focusNode4 = new FocusNode();

  void textSelection(TextEditingController ctrl) {
    ctrl.selection = new TextSelection(
      baseOffset: 0,
      extentOffset: ctrl.text.length,
    );
  }

  String getPin() {
    return ctrl1.text + ctrl2.text + ctrl3.text + ctrl4.text;
  }

  @override
  void dispose() {
    super.dispose();
    ctrl1.dispose();
    ctrl2.dispose();
    ctrl3.dispose();
    ctrl4.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<SignInController>(
        builder: (signinController) {
          if (widget.userPhoneNumber.isBlank) {
            signinController.mobileNumber =
                signinController.getUserMobileNumber();
            ctrl0.text = signinController.mobileNumber;
          } else {
            signinController.mobileNumber = widget.userPhoneNumber;
            ctrl0.text = signinController.mobileNumber;
          }

          return Scaffold(
            resizeToAvoidBottomInset: true,
            bottomNavigationBar: BottomWidget(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                      bottom: SizeConfig.screenHeight * FooterTextPadding),
                  child: !Get.find<SignInController>().isLoading
                      ? FooterButton(
                          title: 'sign_in'.tr,
                          onPress: () {
                            signinController.mobileNumber = ctrl0.text;
                            if (signinController
                                .isInputsValid(signinController.pin.value)) {
                              signinController
                                  .login(signinController.mobileNumber,
                                      signinController.pin.value)
                                  .then((status) async {
                                if (status.isSuccess) {
                                  Get.offAllNamed(
                                      RouteHelper.getDashboardRoute());
                                } else {
                                  showCustomSnackBar(status.message);
                                }
                              });
                            } else
                              showCustomSnackBar(
                                  signinController.errorMessage.value);
                          },
                        )
                      : Center(child: CircularProgressIndicator()),
                  //  child: !Get.find<UserStatusController>().isLoading
                  //     ? FooterButton(
                  //         title: 'next_step'.tr,
                  //         onPress: () {
                  //           if (Get.find<UserStatusController>()
                  //               .isMobileNumberValid()) {
                  //             Get.toNamed(RouteHelper.getOperatorSelectionRoute());
                  //           }
                  //         },
                  //       )
                  //     : Center(child: CircularProgressIndicator()),
                ),
              ],
            ),
            body: SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: AppLeftPadding,
                        right: AppRightPadding,
                        top: 50,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomRaisedButton(text: 'language_toggle'.tr),
                          SizedBox(
                            height: 30,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TitleText(
                                    text: 'tap_agent'.tr,
                                    fontSize: 35,
                                    fontHeight: 1,
                                  ),
                                  TitleText(
                                    text: 'welcome_to'.tr,
                                    fontSize: 35,
                                    fontHeight: 1,
                                  ),
                                ],
                              ),
                              Container(
                                height: getProportionateScreenHeight(70),
                                width: getProportionateScreenHeight(60),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(10)),
                                  image: DecorationImage(
                                      image:
                                          AssetImage(ImageConstants.logo_tap),
                                      fit: BoxFit.scaleDown),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: 36,
                          ),
                          Text(
                            'sign_in_to_tap_agent_account'.tr,
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w300),
                          ),
                          SizedBox(
                            height: 20,
                          ),
                          TitleText(
                            text: 'mobile_number'.tr,
                            fontSize: 18,
                            fontWeight: FontWeight.w300,
                            color: SubTextColor,
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          /*Obx(
                            () => */
                          ShadowedTextField(
                            canEdit: false,
                            ctrl: ctrl0,
                            hintText: '',
                            onChange: (value) {
                              /*ctrl0.text = value;*/
                              /*ctrl0.text = value;
                              ctrl0.selection = TextSelection.fromPosition(
                                  TextPosition(offset: ctrl0.text.length));
                              showCustomSnackBar(ctrl0.text);
                              signinController.mobileNumber = value;*/
                              signinController.mobileNumber = value;
                            },
                          ),
                          //),
                          SizedBox(
                            height: 15,
                          ),
                          Obx(
                            () => signinController.shouldShowError.value
                                ? Text(
                                    signinController.errorMessage.value,
                                    style: TextStyle(
                                        color: ErrorColor,
                                        fontWeight: FontWeight.w300,
                                        fontSize: 16),
                                  )
                                : SizedBox(height: 10),
                          ),
                          SizedBox(
                            height: 30,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TitleText(
                                text: 'pin_number'.tr,
                                fontSize: 18,
                                fontHeight: 1,
                              ),
                              Obx(
                                () => TitleText(
                                  text: signinController.obscurePin.value
                                      ? 'show_pin_number'.tr
                                      : 'hide_pin_number'.tr,
                                  fontSize: 16,
                                  fontHeight: 1,
                                  color: PrimaryColor,
                                  onPress: () {
                                    signinController.obscurePin.value =
                                        !signinController.obscurePin.value;
                                  },
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          Obx(
                            () => PinCodeTextField(
                              appContext: context,
                              length: 4,
                              obscureText: signinController.obscurePin.value,
                              animationType: AnimationType.fade,
                              pinTheme: PinTheme(
                                shape: PinCodeFieldShape.box,
                                borderRadius: BorderRadius.circular(5),
                                fieldHeight: SizeConfig.screenHeight * 0.07,
                                fieldWidth:
                                    (SizeConfig.screenWidth - (40 + 120)) / 4,
                                activeFillColor: Colors.white,
                                activeColor: Colors.grey.withOpacity(.5),
                                selectedColor: PrimaryColor,
                                inactiveColor: Colors.grey.withOpacity(.5),
                              ),
                              animationDuration: Duration(milliseconds: 300),
                              backgroundColor: Colors.white,
                              enableActiveFill: false,
                              keyboardType: TextInputType.number,
                              //errorAnimationController: errorController,
                              controller: ctrl1,
                              onCompleted: (v) {
                                print("Completed");
                              },
                              onChanged: (value) {
                                print(value);
                                setState(() {
                                  signinController.pin.value = value;
                                });
                              },
                              beforeTextPaste: (text) {
                                print("Allowing to paste $text");
                                //if you return true then it will show the paste confirmation dialog. Otherwise if false, then nothing will happen.
                                //but you can show anything you want here, like your pop up saying wrong paste format or etc
                                return false;
                              },
                            ),
                          ),

                          // Container(
                          //   child: Obx(
                          //     () => Row(
                          //       mainAxisAlignment:
                          //           MainAxisAlignment.spaceBetween,
                          //       crossAxisAlignment: CrossAxisAlignment.start,
                          //       children: [
                          //         DigitInput(
                          //             ctrl: ctrl1,
                          //             obscureText:
                          //                 signinController.obscurePin.value,
                          //             focusNode: focusNode1,
                          //             onChange: (val) {
                          //               //validation(ctrl1);
                          //               if (ctrl1.text.length != 0) {
                          //                 FocusScope.of(context)
                          //                     .requestFocus(focusNode2);
                          //                 textSelection(ctrl2);
                          //               }
                          //             },
                          //             onTap: () => textSelection(ctrl1),
                          //             height: SizeConfig.screenHeight * 0.07,
                          //             width: (SizeConfig.screenWidth -
                          //                     (40 + 120)) /
                          //                 4),
                          //         DigitInput(
                          //             ctrl: ctrl2,
                          //             obscureText:
                          //                 signinController.obscurePin.value,
                          //             focusNode: focusNode2,
                          //             onChange: (val) {
                          //               //validation(ctrl2);
                          //               if (ctrl2.text.length == 0) {
                          //                 FocusScope.of(context)
                          //                     .requestFocus(focusNode1);
                          //                 textSelection(ctrl1);
                          //               } else {
                          //                 FocusScope.of(context)
                          //                     .requestFocus(focusNode3);
                          //                 textSelection(ctrl3);
                          //               }
                          //             },
                          //             onTap: () => textSelection(ctrl2),
                          //             height: SizeConfig.screenHeight * 0.07,
                          //             width: (SizeConfig.screenWidth -
                          //                     (40 + 120)) /
                          //                 4),
                          //         DigitInput(
                          //             ctrl: ctrl3,
                          //             obscureText:
                          //                 signinController.obscurePin.value,
                          //             focusNode: focusNode3,
                          //             onChange: (val) {
                          //               //validation(ctrl3);
                          //               if (ctrl3.text.length == 0) {
                          //                 FocusScope.of(context)
                          //                     .requestFocus(focusNode2);
                          //                 textSelection(ctrl2);
                          //               } else {
                          //                 FocusScope.of(context)
                          //                     .requestFocus(focusNode4);
                          //                 textSelection(ctrl4);
                          //               }
                          //             },
                          //             onTap: () => textSelection(ctrl3),
                          //             height: SizeConfig.screenHeight * 0.07,
                          //             width: (SizeConfig.screenWidth -
                          //                     (40 + 120)) /
                          //                 4),
                          //         DigitInput(
                          //             ctrl: ctrl4,
                          //             obscureText:
                          //                 signinController.obscurePin.value,
                          //             focusNode: focusNode4,
                          //             onChange: (val) {
                          //               //validation(ctrl6);
                          //               if (ctrl4.text.length == 0) {
                          //                 FocusScope.of(context)
                          //                     .requestFocus(focusNode3);
                          //                 textSelection(ctrl3);
                          //               } else {
                          //                 FocusScope.of(context).unfocus();
                          //               }
                          //             },
                          //             onTap: () => textSelection(ctrl4),
                          //             height: SizeConfig.screenHeight * 0.07,
                          //             width: (SizeConfig.screenWidth -
                          //                     (40 + 120)) /
                          //                 4),
                          //       ],
                          //     ),
                          //   ),
                          // ),
                          SizedBox(
                            height: 25,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.phone,
                                color: PrimaryColor,
                                size: 16,
                              ),
                              SizedBox(
                                width: 5,
                              ),
                              TitleText(
                                text: 'forgot_pin_call_customer_care'.tr,
                                color: SubTextColor,
                                fontSize: 16,
                                onPress: () {
                                  //Navigator.pushNamed(context, '/forget-pin');
                                  Get.toNamed(RouteHelper.getForgotPinRoute());
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    //},
                    //),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

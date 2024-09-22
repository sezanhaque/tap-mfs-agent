import 'package:agentapp/controller/localization_controller.dart';
import 'package:agentapp/controller/sign_in_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/bottom_widget.dart';
import 'package:agentapp/view/commonComponents/custom_raised_button.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:agentapp/view/commonComponents/shadowed_text_field.dart';
import 'package:agentapp/view/commonComponents/title_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:telephony/telephony.dart';

class SignInScreen extends StatefulWidget {
  String? userPhoneNumber;

  SignInScreen({
    required this.userPhoneNumber,
  });

  @override
  _SignInScreenState createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  TextEditingController ctrl0 = new TextEditingController();
  TextEditingController ctrl1 = new TextEditingController();
  final telephony = Telephony.instance;

  @override
  void dispose() {
    super.dispose();
    //ctrl1.dispose();
  }

  Future<bool> checkSimState() async {
    bool isCurrentSimReady = (await telephony.simState) == SimState.READY;
    return isCurrentSimReady;
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<SignInController>(
        initState: (_) async {
          Get.find<SignInController>().pin = "".obs;
          if (!await checkSimState()) {
            Get.find<SignInController>().unBindUser();
          }
        },
        builder: (signinController) {
          if (widget.userPhoneNumber.isBlank!) {
            signinController.mobileNumber =
                signinController.getUserMobileNumber();
            ctrl0.text = signinController.mobileNumber!;
          } else {
            signinController.mobileNumber = widget.userPhoneNumber;
            ctrl0.text = signinController.mobileNumber!;
          }

          return Scaffold(
            resizeToAvoidBottomInset: true,
            bottomNavigationBar: BottomWidget(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                      bottom: SizeConfig.screenHeight! * FooterTextPadding),
                  child: !Get.find<SignInController>().isLoading
                      ? FooterButton(
                          title: 'sign_in'.tr,
                          onPress: signinController.isInputsValid()
                              ? () {
                                  signinController.mobileNumber = ctrl0.text;
                                  signinController
                                      .checkUserStatus()
                                      .then((checkUser) async {
                                    if (checkUser.isSuccess) {
                                      signinController
                                          .login()
                                          .then((loginStatus) async {
                                        if (loginStatus.isSuccess) {
                                          Get.offAllNamed(
                                              RouteHelper.getDashboardRoute());
                                        } else {
                                          showSnackBar(
                                              message: loginStatus.message,
                                              type: SnackbarType.Failed.index,
                                              position: SnackPosition.TOP);
                                          //showCustomSnackBar(loginStatus.message);
                                          // Get.dialog(ConfirmDialog(
                                          //   text: "login_pin_error_message".tr,
                                          // ));
                                        }
                                      });
                                    } else {
                                      showSnackBar(
                                          message: checkUser.message,
                                          type: SnackbarType.Failed.index,
                                          position: SnackPosition.TOP);
                                    }
                                  });
                                }
                              : null,
                        )
                      : Center(child: CircularProgressIndicator()),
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
                          CustomRaisedButton(
                            text: 'language_toggle'.tr,
                            onTap: () {
                              Get.find<LocalizationController>()
                                  .toggleLanguage();
                            },
                          ),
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
                                    text: 'sign_in_header_1st_line'.tr,
                                    fontSize: 35,
                                    fontHeight: 1,
                                  ),
                                  TitleText(
                                    text: 'sign_in_header_2nd_line'.tr,
                                    fontSize: 35,
                                    fontHeight: 1,
                                  ),
                                ],
                              ),
                              Container(
                                height: getProportionateScreenHeight(70),
                                width: getProportionateScreenHeight(70),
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
                          ShadowedTextField(
                            canEdit: false,
                            ctrl: ctrl0,
                            hintText: '',
                            onChange: (value) {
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
                              obscureText: signinController.obscurePin.value,
                              appContext: context,
                              length: 4,
                              // obscureText: signinController.obscurePin.value,
                              animationType: AnimationType.fade,
                              pinTheme: PinTheme(
                                shape: PinCodeFieldShape.box,
                                borderRadius: BorderRadius.circular(5),
                                fieldHeight: SizeConfig.screenHeight! * 0.07,
                                fieldWidth:
                                    (SizeConfig.screenWidth! - (40 + 120)) / 4,
                                activeColor: Colors.grey.withOpacity(.5),
                                selectedColor: PrimaryColor,
                                inactiveColor: Colors.grey.withOpacity(.5),
                                inactiveFillColor: Colors.white,
                                activeFillColor: Colors.white,
                                selectedFillColor: Colors.white,
                              ),
                              animationDuration: Duration(milliseconds: 300),
                              backgroundColor: Colors.white,
                              enableActiveFill: true,

                              keyboardType: TextInputType.number,
                              boxShadows: [ShadowMedium],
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
                          SizedBox(
                            height: 25,
                          ),
                          Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 5, horizontal: 0),
                                  child: Icon(
                                    Icons.phone,
                                    color: PrimaryColor,
                                    size: 16,
                                  ),
                                ),
                                SizedBox(
                                  width: 5,
                                ),
                                Flexible(
                                  child: TitleText(
                                    textAlign: TextAlign.center,
                                    text: 'forgot_pin_call_customer_care'.tr,
                                    color: SubTextColor,
                                    fontSize: 16,
                                    onPress: () {
                                      //Navigator.pushNamed(context, '/forget-pin');
                                      Get.toNamed(
                                          RouteHelper.getForgotPinRoute());
                                    },
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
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

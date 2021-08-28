import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:mfs_agent/controller/pin_change_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/view/base/custom_text_field.dart';
import 'package:mfs_agent/view/screens/commonComponents/bottom_widget.dart';
import 'dart:convert';

import 'package:mfs_agent/view/screens/commonComponents/common_appbar.dart';
import 'package:mfs_agent/view/screens/commonComponents/footer_button.dart';
import 'package:path/path.dart';

class PinChangeScreen extends StatefulWidget {
  @override
  _PinChangeScreenState createState() => _PinChangeScreenState();
}

class _PinChangeScreenState extends State<PinChangeScreen> {
  bool validCurrentPin = false;
  bool validNewpin = false;
  bool validconfirmPin = false;
  // updatePin() async {
  //   Map<String, dynamic> params = {
  //     "oldPin" : "${currentPin}",
  //     "newPin" : "${newPin}"
  //   };

  //   try {
  //     await ApiClient(null).submitToUpdatePin(params).then((value) {
  //       setState(() {
  //         loadingStatus = true;
  //       });
  //       showDialog(context: context, builder: (BuildContext context){
  //         return loadingStatus ? LoadingDialog(
  //             context: context,
  //             imageName: ICON_LOADING,
  //             loadingMessage: TEXT_LOADING_PIN_CHANGE
  //         ) : BasicDialogue(
  //             context: context,
  //             onPressed:    () =>  Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => LoginPage()), (Route<dynamic> route) => false),
  //             imageName: ICON_SUCCESS_ICON,
  //             loadingMessage: TEXT_PIN_CHANGE_SUCCESS,
  //             buttonText: TEXT_SIGN_IN,
  //             buttonColor: COLOR_ACCENT
  //         ) ;
  //       });
  //       setState(() {
  //         loadingStatus = false;
  //       });
  //     });
  //   } catch (error, stacktrace) {
  //     setState(() {
  //       loadingStatus = true;
  //     });
  //     showDialog(context: context, builder: (BuildContext context){
  //       return loadingStatus ? LoadingDialog(
  //           context: context,
  //           imageName: ICON_LOADING,
  //           loadingMessage: TEXT_LOADING_PIN_CHANGE
  //       ) : BasicDialogue(
  //           context: context,
  //           onPressed: () => Navigator.pop(context),
  //           imageName: ICON_FAILED,
  //           loadingMessage: TEXT_CURRENT_PIN_MATCH_ERROR,
  //           buttonText: TEXT_TRY_AGAIN,
  //           buttonColor: COLOR_ERROR_TEXT
  //       );
  //     });
  //     setState(() {
  //       loadingStatus = false;
  //     });
  //     print("Exception occurred: $error stackTrace: $stacktrace");
  //     return BaseModel()..setException(ServerError.withError(error: error as DioError));
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(text: "text_change_pin".tr),
      body: SafeArea(
        child: GetBuilder<PinChangeController>(builder: (pinController) {
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  CustomTextField(
                    hintText: "current_pin".tr,
                    isPassword: true,
                    onChanged: (value) {
                      pinController.currentPin = value;

                      setState(() {
                        validCurrentPin = pinController.isInputsValid(
                            pinController.currentPin,
                            pinController.currentPinErrMsg);
                      });
                    },
                  ),
                  Obx(
                    () => pinController.currentPinErrMsg != ''
                        ? Text(
                            pinController.currentPinErrMsg.value,
                            style: TextStyle(
                                color: ErrorColor,
                                fontWeight: FontWeight.w300,
                                fontSize: 16),
                          )
                        : SizedBox(height: 10),
                  ),
                  SpaceVerticalLarge(),
                  CustomTextField(
                    hintText: "new_pin".tr,
                    isPassword: true,
                    onChanged: (value) {
                      pinController.newPin = value;

                      setState(() {
                        validNewpin = pinController.isInputsValid(
                            pinController.newPin, pinController.newPinErrMsg);
                      });
                    },
                  ),
                  Obx(
                    () => pinController.newPinErrMsg != ''
                        ? Text(
                            pinController.newPinErrMsg.value,
                            style: TextStyle(
                                color: ErrorColor,
                                fontWeight: FontWeight.w300,
                                fontSize: 16),
                          )
                        : SizedBox(height: 10),
                  ),
                  SpaceVerticalLarge(),
                  CustomTextField(
                    hintText: "confirm_new_pin".tr,
                    isPassword: true,
                    onChanged: (value) {
                      pinController.confirmNewPin = value;

                      setState(() {
                        validconfirmPin = pinController.isInputsValid(
                                pinController.confirmNewPin,
                                pinController.confirmPinErrMsg) &&
                            pinController.confirmPinErrMsg == '';
                      });

                      pinController.confirmPinErrMsg.value =
                          pinController.confirmNewPin != pinController.newPin
                              ? "pin_do_not_match".tr
                              : "";
                    },
                  ),
                  Obx(
                    () => pinController.confirmPinErrMsg != ''
                        ? Text(
                            pinController.confirmPinErrMsg.value,
                            style: TextStyle(
                                color: ErrorColor,
                                fontWeight: FontWeight.w300,
                                fontSize: 16),
                          )
                        : SizedBox(height: 10),
                  ),
                  SpaceVerticalLarge(),
                ],
              ),
            ),
          );
        }),
      ),
      bottomNavigationBar: BottomWidget(
        children: [
          Padding(
            padding: EdgeInsets.only(
                bottom: SizeConfig.screenHeight * FooterTextPadding),
            child: FooterButton(
              title: 'next_step'.tr,
              onPress: validCurrentPin && validNewpin && validconfirmPin
                  ? () {}
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:mfs_agent/controller/pin_change_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/common_appbar.dart';
import 'package:mfs_agent/view/commonComponents/custom_snackbar.dart';
import 'package:mfs_agent/view/commonComponents/custom_text_field.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';

class PinChangeScreen extends StatefulWidget {
  @override
  _PinChangeScreenState createState() => _PinChangeScreenState();
}

class _PinChangeScreenState extends State<PinChangeScreen> {
  bool validCurrentPin = false;
  bool validNewpin = false;
  bool validconfirmPin = false;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: GetBuilder<PinChangeController>(builder: (pinController) {
        return Scaffold(
          appBar: CommonAppBar(text: "text_change_pin".tr),
          bottomNavigationBar: BottomWidget(
            children: [
              Padding(
                padding: EdgeInsets.only(
                    bottom: SizeConfig.screenHeight * FooterTextPadding),
                child: !pinController.isLoading
                    ? FooterButton(
                        title: 'next_step'.tr,
                        onPress: validCurrentPin &&
                                validNewpin &&
                                validconfirmPin
                            ? () {
                                pinController.pinUpdate().then((status) async {
                                  if (status.isSuccess) {
                                    showCustomSnackBar("Successfully updated.");
                                  } else {
                                    showCustomSnackBar(status.message);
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

                      pinController.confirmPinErrMsg.value =
                          pinController.confirmNewPin != pinController.newPin
                              ? "pin_do_not_match".tr
                              : "";

                      setState(() {
                        validconfirmPin = pinController.confirmPinErrMsg == '';
                      });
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
          ),
        );
      }),
    );
  }
}

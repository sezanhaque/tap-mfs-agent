import 'package:agentapp/controller/pin_change_controller.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/bottom_widget.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:agentapp/view/commonComponents/shadowed_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';

import '../../../helper/app_utlis.dart';

enum PinType { CurrentPin, NewPin, ConfirmNewPin }

class PinChangeScreen extends StatefulWidget {
  @override
  _PinChangeScreenState createState() => _PinChangeScreenState();
}

class _PinChangeScreenState extends State<PinChangeScreen> {
  GlobalKey<FormBuilderState> formKey = GlobalKey<FormBuilderState>();
  TextEditingController currentPinController = new TextEditingController(
    text: "",
  );
  TextEditingController confirmNewPinController = new TextEditingController(
    text: "",
  );
  TextEditingController newPinController = new TextEditingController(text: "");

  bool hideCurrentPinInput = true;
  bool hideNewPinInput = true;
  bool hideConfirmNewPinInput = true;

  pinVisibilityToggle(int passwordType) {
    if (passwordType == PinType.CurrentPin.index) {
      hideCurrentPinInput = !hideCurrentPinInput;
    } else if (passwordType == PinType.NewPin.index) {
      hideNewPinInput = !hideNewPinInput;
    } else if (passwordType == PinType.ConfirmNewPin.index) {
      hideConfirmNewPinInput = !hideConfirmNewPinInput;
    }
    setState(() {});
  }

  bool? checkFieldHasError(formControlName) {
    if (formKey.currentState != null &&
        formKey.currentState!.fields.containsKey(formControlName)) {
      return formKey.currentState?.fields[formControlName]?.hasError;
    }
    print('here');
    return false;
  }

  String? pinValidator(val) {
    if (val.trim() == '') {
      return "required".tr;
    } else if (val.length != 4) {
      return "enter_a_valid_pin".tr;
    } else {
      return null;
    }
  }

  String? newPinValidator(val) {
    String? result = pinValidator(val);
    if (result == null) {
      if (currentPinController.text.trim() != '' &&
          newPinController.text == currentPinController.text) {
        return "new_pin_not_old_pin".tr;
      }
      String pattern = r'(\d)\1{3}';
      // r'\+?(88)?0?1[3456789][0-9]{8}\b';
      RegExp regExp = new RegExp(pattern);
      if (regExp.hasMatch(val)) {
        return "enter_non_same_digits_pin".tr;
      }
      if ("0123456789".contains(val) || "9876543210".contains(val)) {
        return "enter_non_series_digits_pin".tr;
      }
      if (val == val.split('').reversed.join()) {
        return "enter_non_palindrome_digits_pin".tr;
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: GetBuilder<PinChangeController>(
        builder: (pinController) {
          return Scaffold(
            appBar: CustomAppBar(title: "text_change_pin".tr),
            // appBar: CommonAppBar(text: "text_change_pin".tr),
            bottomNavigationBar: BottomWidget(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    bottom: SizeConfig.screenHeight! * FooterTextPadding,
                  ),
                  child: !pinController.isLoading
                      ? FooterButton(
                          title: 'next'.tr,
                          onPress: () {
                            setState(() {});
                            if (formKey.currentState != null &&
                                formKey.currentState!.validate()) {
                              pinController.pinUpdate(
                                currentPinController.text,
                                newPinController.text,
                              );
                            }
                            // showMessageDialog(
                            //     isError: true,
                            //     bodyContent: Text(
                            //       "Failed!",
                            //       textAlign: TextAlign.center,
                            //     ));
                          },
                        )
                      : Center(child: CircularProgressIndicator()),
                ),
              ],
            ),
            body: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: FormBuilder(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      SpaceVerticalMedium(),
                      ShadowedTextField(
                        suffixIconPath: hideCurrentPinInput
                            ? ImageConstants.ICON_SHOW_PASSWORD
                            : ImageConstants.ICON_HIDE_PASSWORD,
                        suffixIconOnTap: () =>
                            pinVisibilityToggle(PinType.CurrentPin.index),
                        formKey: formKey,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                        ],
                        ctrl: currentPinController,
                        maxLength: 4,
                        formControlName: 'currentPin',
                        hintText: "current_pin".tr,
                        obscureText: hideCurrentPinInput,
                        validator: (val) => pinValidator(val),
                      ),
                      SpaceVerticalMedium(),
                      ShadowedTextField(
                        formKey: formKey,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                        ],
                        ctrl: newPinController,
                        maxLength: 4,
                        formControlName: 'newPin',
                        hintText: "new_pin".tr,
                        suffixIconPath: hideNewPinInput
                            ? ImageConstants.ICON_SHOW_PASSWORD
                            : ImageConstants.ICON_HIDE_PASSWORD,
                        suffixIconOnTap: () =>
                            pinVisibilityToggle(PinType.NewPin.index),
                        obscureText: hideNewPinInput,
                        validator: (val) => newPinValidator(val),
                      ),
                      SpaceVerticalMedium(),
                      ShadowedTextField(
                        formKey: formKey,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                        ],
                        ctrl: confirmNewPinController,
                        maxLength: 4,
                        formControlName: 'confirm_new_pin',
                        hintText: "confirm_new_pin".tr,
                        suffixIconPath: hideConfirmNewPinInput
                            ? ImageConstants.ICON_SHOW_PASSWORD
                            : ImageConstants.ICON_HIDE_PASSWORD,
                        suffixIconOnTap: () =>
                            pinVisibilityToggle(PinType.ConfirmNewPin.index),
                        obscureText: hideConfirmNewPinInput,
                        validator: (val) {
                          if (confirmNewPinController.text.trim() == '') {
                            return "required".tr;
                          } else if (confirmNewPinController.text !=
                              newPinController.text) {
                            return "pin_do_not_match".tr;
                          }
                          return null;
                        },
                      ),
                      SpaceVerticalMedium(),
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

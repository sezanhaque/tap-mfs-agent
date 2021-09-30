import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:mfs_agent/controller/pin_change_controller.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/common_appbar.dart';
import 'package:mfs_agent/view/commonComponents/custom_snackbar.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/commonComponents/shadowed_text_field.dart';

enum TrnsType { CurrentPin, NewPin, ConfirmNewPin }

class PinChangeScreen extends StatefulWidget {
  @override
  _PinChangeScreenState createState() => _PinChangeScreenState();
}

class _PinChangeScreenState extends State<PinChangeScreen> {
  GlobalKey<FormBuilderState> formKey = GlobalKey<FormBuilderState>();
  TextEditingController currentPinController =
      new TextEditingController(text: "");
  TextEditingController confirmNewPinController =
      new TextEditingController(text: "");
  TextEditingController newPinController = new TextEditingController(text: "");

  bool hideCurrentPinInput = true;
  bool hideNewPinInput = true;
  bool hideConfirmNewPinInput = true;

  pinVisibilityToggle(int passwordType) {
    if (passwordType == TrnsType.CurrentPin.index) {
      hideCurrentPinInput = !hideCurrentPinInput;
    } else if (passwordType == TrnsType.NewPin.index) {
      hideNewPinInput = !hideNewPinInput;
    } else if (passwordType == TrnsType.ConfirmNewPin.index) {
      hideConfirmNewPinInput = !hideConfirmNewPinInput;
    }
    setState(() {});
  }

  bool checkFieldHasError(formControlName) {
    if (formKey.currentState != null &&
        formKey.currentState.fields != null &&
        formKey.currentState.fields.containsKey(formControlName)) {
      return formKey?.currentState?.fields[formControlName]?.hasError;
    }
    print('here');
    return false;
  }

  String pinValidator(val) {
    if (val.trim() == '') {
      return "required".tr;
    } else if (val.length != 4) {
      return "enter_a_valid_pin".tr;
    } else {
      return null;
    }
  }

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
                        title: 'next'.tr,
                        onPress: () {
                          setState(() {});
                          if (formKey.currentState != null &&
                              formKey.currentState.validate()) {
                            pinController
                                .pinUpdate(currentPinController.text,
                                    newPinController.text)
                                .then((status) async {
                              if (status.isSuccess) {
                                showCustomSnackBar("Successfully updated.");
                              } else {
                                showCustomSnackBar(status.message);
                              }
                            });
                          }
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
                          ? ImageConstants.ICON_HIDE_PASSWORD
                          : ImageConstants.ICON_SHOW_PASSWORD,
                      suffixIconOnTap: () =>
                          pinVisibilityToggle(TrnsType.CurrentPin.index),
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
                          ? ImageConstants.ICON_HIDE_PASSWORD
                          : ImageConstants.ICON_SHOW_PASSWORD,
                      suffixIconOnTap: () =>
                          pinVisibilityToggle(TrnsType.NewPin.index),
                      obscureText: hideNewPinInput,
                      validator: (val) => pinValidator(val),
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
                          ? ImageConstants.ICON_HIDE_PASSWORD
                          : ImageConstants.ICON_SHOW_PASSWORD,
                      suffixIconOnTap: () =>
                          pinVisibilityToggle(TrnsType.ConfirmNewPin.index),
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
      }),
    );
  }
}

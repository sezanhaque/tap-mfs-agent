import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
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

class PinChangeScreen extends StatefulWidget {
  @override
  _PinChangeScreenState createState() => _PinChangeScreenState();
}

class _PinChangeScreenState extends State<PinChangeScreen> {
  bool _obscureTextCurrentPin = true;
  bool _obscureTextNewPin = true;
  bool _obscureTextNewConfirmPin = true;

  String newPassword;
  String confirmNewPassword;
  String currentPin;
  String newPin;

  bool isConfirmNewPasswordCorrect = false;

  bool buttonStatus = false;
  bool loadingStatus = false;

  showConfirmNewPasswordError() {
    setState(() {
      isConfirmNewPasswordCorrect = false;
    });
  }

  hideConfirmNewPasswordError() {
    setState(() {
      isConfirmNewPasswordCorrect = true;
    });
  }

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
      appBar: CommonAppBar(text: "পিন পরিবর্তন"),
      body: SafeArea(
        child: GetBuilder<PinChangeController>(builder: (pinController) {
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // ShadowedTextField(
                  //   hintText: "বর্তমান পিন",
                  // ),
                  CustomTextField(
                    hintText: "বর্তমান পিন",
                    isPassword: true,
                    onChanged: (value) {
                      if (value.length > 3) {
                        currentPin = base64.encode(utf8.encode(value.trim()));
                      }
                    },
                  ),
                  SpaceVerticalLarge(),
                  CustomTextField(
                    hintText: "নতুন পিন",
                    isPassword: true,
                    onChanged: (value) {
                      if (value.length > 3) {
                        newPin = base64.encode(utf8.encode(value.trim()));
                      }
                    },
                  ),
                  SpaceVerticalLarge(),
                  CustomTextField(
                    hintText: "কনফার্ম নতুন পিন",
                    isPassword: true,
                    onChanged: (value) {
                      if (value.length > 3) {
                        confirmNewPassword =
                            base64.encode(utf8.encode(value.trim()));
                      }
                    },
                  ),
                  SpaceVerticalLarge(),
                  // CustomInputText(
                  //   title: "বর্তমান পিন",
                  //   hint: '',
                  //   suffixIcon: _obscureTextCurrentPin
                  //       ? ImageConstants.ICON_HIDE_PASSWORD
                  //       : ImageConstants.ICON_SHOW_PASSWORD,
                  //   pinStatus: _currentPin,
                  //   isObscureText: _obscureTextCurrentPin,
                  //   textChangeListener: (value) {
                  //     if (value.length > 3) {
                  //       currentPin = base64.encode(utf8.encode(value.trim()));
                  //       enableButton();
                  //     } else {
                  //       disableButton();
                  //     }
                  //   },
                  // ),
                  // CustomInputText(
                  //   title: "নতুন পিন",
                  //   hint: '',
                  //   suffixIcon: _obscureTextNewPin
                  //       ? ImageConstants.ICON_HIDE_PASSWORD
                  //       : ImageConstants.ICON_SHOW_PASSWORD,
                  //   pinStatus: _newPin,
                  //   isObscureText: _obscureTextNewPin,
                  //   textChangeListener: (value) {
                  //     print(value);
                  //     newPassword = value.toString();
                  //     if (value.length > 3) {
                  //       newPin = base64.encode(utf8.encode(value.trim()));
                  //       enableButton();
                  //     } else {
                  //       disableButton();
                  //     }
                  //   },
                  // ),
                  // SizedBox(
                  //   height: 10,
                  // ),
                  // CustomInputText(
                  //   title: "কনফার্ম নতুন পিন",
                  //   hint: '',
                  //   suffixIcon: _obscureTextNewConfirmPin
                  //       ? ImageConstants.ICON_HIDE_PASSWORD
                  //       : ImageConstants.ICON_SHOW_PASSWORD,
                  //   pinStatus: _newConfirmPin,
                  //   isObscureText: _obscureTextNewConfirmPin,
                  //   textChangeListener: (value) {
                  //     print(value);
                  //     confirmNewPassword = value.toString();
                  //     if (value.length > 3) {
                  //       enableButton();
                  //     } else {
                  //       disableButton();
                  //     }
                  //   },
                  //   errorTitle: "পিন নাম্বার মিলে নি",
                  //   isShowErrorMsg: isConfirmNewPasswordCorrect,
                  // ),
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
              title: 'পরবর্তী ধাপ',
              onPress: buttonStatus
                  ? () {
                      newPassword == confirmNewPassword
                          ? () {}
                          : hideConfirmNewPasswordError();
                    }
                  : null,
            ),
          ),
        ],
      ),
      // bottomNavigationBar: Padding(
      //   padding: EdgeInsets.only(left: 20, right: 20),
      //   child: CommonButton(
      //     title: "কনফার্ম করুন",
      //     buttonColor: Colors.green,
      //     callback: () {
      //       newPassword == confirmNewPassword
      //           ? () {}
      //           : hideConfirmNewPasswordError();
      //     },
      //     isButtonEnabled: buttonStatus,
      //   ),
      // ),
    );
  }
}

class CustomInputText extends StatelessWidget {
  String title, hint;
  String errorTitle = "";
  bool isShowErrorMsg = false;
  ValueChanged<String> textChangeListener;
  String suffixIcon;
  var pinStatus;
  bool isObscureText = false;
  TextEditingController inputController = TextEditingController();
  String inputText;

  CustomInputText(
      {@required this.title,
      @required this.hint,
      @required this.textChangeListener,
      this.errorTitle = '',
      this.isShowErrorMsg = false,
      @required this.suffixIcon,
      this.pinStatus,
      this.inputController,
      this.isObscureText = false,
      this.inputText = ''});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: TextStyle(
            color: COLOR_INPUT_TEXT,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),

        Container(
          alignment: Alignment.centerLeft,
          height: 70,
          child: TextField(
            controller: inputController,
            onChanged: textChangeListener,
            keyboardType: TextInputType.text,
            style: TextStyle(
              color: COLOR_INPUT_TEXT,
            ),
            decoration: InputDecoration(
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(
                    color: isShowErrorMsg ? ErrorColor : COLOR_INPUT_TEXT),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
                    color: isShowErrorMsg ? ErrorColor : COLOR_INPUT_TEXT),
              ),
              contentPadding: EdgeInsets.only(
                top: 14,
                left: 10,
              ),
              suffixIcon: isShowErrorMsg
                  ? Icon(Icons.error, color: ErrorColor)
                  : IconButton(
                      onPressed: pinStatus,
                      icon: SvgPicture.asset(
                        suffixIcon,
                        matchTextDirection: true,
                      )),
              filled: true,
              fillColor: COLOR_INPUT_TEXT_BACKGROUND,
              hintText: hint,
              hintStyle: TextStyle(
                color: SubTextColor,
              ),
            ),
            obscureText: isObscureText,
          ),
        ),

        //error Title text
        Text(
          isShowErrorMsg ? errorTitle : "",
          style: TextStyle(
            color: ErrorColor,
            fontSize: 14,
            fontWeight: FontWeight.normal,
          ),
        ),
      ],
    );
  }
}

class CommonButton extends StatelessWidget {
  String title;
  VoidCallback callback;
  bool isButtonEnabled;
  Color buttonColor;
  Color textColor;
  double verticalPadding;

  CommonButton(
      {@required this.title,
      @required this.callback,
      @required this.isButtonEnabled,
      this.buttonColor,
      this.textColor,
      this.verticalPadding});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
          vertical: verticalPadding == null ? 30 : verticalPadding = 1),
      width: double.infinity,
      child: RaisedButton(
        elevation: 5,
        // onPressed: () => print('Login button pressed'),
        // onPressed: callback,
        onPressed: isButtonEnabled ? callback : null,
        padding: EdgeInsets.all(15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(5),
        ),
        color: buttonColor != null ? buttonColor : PrimaryColor,
        child: Text(
          title,
          style: TextStyle(
            color: textColor != null ? textColor : Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

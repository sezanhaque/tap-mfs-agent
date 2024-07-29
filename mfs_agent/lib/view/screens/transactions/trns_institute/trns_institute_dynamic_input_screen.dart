import 'package:agentapp/controller/form_controller.dart';
import 'package:agentapp/controller/institute_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/institute_config_data_model.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/app_util.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/bottom_widget.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/dynamic_text_field.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:agentapp/view/commonComponents/shadowed_dropdown_field.dart';
import 'package:agentapp/view/commonComponents/shadowed_radio_button.dart';
import 'package:agentapp/view/commonComponents/shadowed_text_field.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';

class TrnsInstituteDynamicInputScreen extends StatelessWidget {
  String feeTypeName;
  List<FieldList> fieldList;
  dynamic argumentData = Get.arguments;
  InstituteController controller = Get.find<InstituteController>();

  TrnsInstituteDynamicInputScreen(
      {@required this.feeTypeName, @required this.fieldList}) {}

  /// Widget for rendering Title section.
  /// It will render logo, Name of the Institute.
  Widget titleBarUnderline(InstituteController controller) {
    return Column(
      children: [
        Row(
          children: [
            CachedNetworkImage(
              width: Dimensions.LOGO_WIDTH,
              height: Dimensions.LOGO_HEIGHT,
              imageUrl: controller.selectedInstitute.logo,
              placeholder: (context, url) => CircularProgressIndicator(),
              errorWidget: (context, url, error) =>
                  // Icon(Icons.error),
                  Image.asset(ImageConstants.TAP_LOGO, fit: BoxFit.contain),
            ),
            SpaceHorizontalMedium(),
            Expanded(
              child: Text(
                controller.selectedInstitute.name,
                textAlign: TextAlign.start,
                style: TextStyle(fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE),
              ),
            ),
          ],
        ),
        SpaceVerticalSmall(),
        Container(
          height: .2,
          color: SubTextColor,
        ),
      ],
    );
  }

  void onNextTap() {
    // if (controller.formBuilderKey.currentState.validate()) {
    //   print("controller: ${controller.dynamicInputFieldValues}");
    // }
    FormController formController = Get.find<FormController>();
    // if (formController.formKey.currentState?.validate() ?? false) {
    //   // Handle form submission
    //   Get.snackbar('Success', 'Form is valid and submitted');
    // } else {
    //   Get.snackbar('Error', 'Please fill all required fields');
    // }
    formController.formKey.currentState?.validate();
    print("controller: ${controller.dynamicInputFieldValues}");
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<InstituteController>(
        initState: (_) async {
          feeTypeName = argumentData[0]['feeTypeName'];
          controller.fieldList = argumentData[1]['fieldList'];
          // Sort the fieldList by sequence
          controller.fieldList.sort((a, b) => a.sequence.compareTo(b.sequence));

          controller.initializeFieldValues(controller.fieldList);

          controller.selectedBillUserType = BillUserType.Self.index;
        },
        builder: (controller) {
          return Scaffold(
            appBar: CustomAppBar(
              title: "institution_bill".tr,
            ),
            body: Padding(
              padding: EdgeInsets.only(
                  left: AppLeftPadding, right: AppRightPadding, top: 30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  titleBarUnderline(controller),
                  SpaceVerticalMedium(),
                  Expanded(
                    child: Obx(() {
                      if (controller.isLoading.value) {
                        return Center(child: CircularProgressIndicator());
                      } else if (controller.fieldList.isEmpty) {
                        return Center(child: Text("data_not_found".tr));
                      } else {
                        return DynamicForm();
                        // return ListView.builder(
                        //   shrinkWrap: true,
                        //   physics: AlwaysScrollableScrollPhysics(),
                        //   itemCount: controller.fieldList.length,
                        //   itemBuilder: (context, index) {
                        //     return FieldWidget(
                        //         field: controller.fieldList[index]);
                        //   },
                        // );
                      }
                    }),
                  ),
                ],
              ),
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () {
                // You can access the field values here
                // print(controller.dynamicInputFieldValues);
              },
              child: Icon(Icons.save),
            ),
            bottomNavigationBar: BottomWidget(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                      bottom: SizeConfig.screenHeight * FooterTextPadding),
                  child: controller.isLoading.value
                      ? Container(
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : FooterButton(
                          title: 'next'.tr,
                          onPress: onNextTap,
                          // onPress: controller.isLoading.value == false
                          //     ? null
                          //     : () => onNextTap()
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class FieldWidget extends StatelessWidget {
  final FieldList field;
  final InstituteController controller = Get.find<InstituteController>();

  FieldWidget({@required this.field});

  /// Function to get Text input type
  TextInputType _getInputType(String type) {
    switch (type) {
      case 'text':
        return TextInputType.text;
      case 'multiline':
        return TextInputType.multiline;
      case 'number':
        return TextInputType.number;
      case 'phone':
        return TextInputType.phone;
      case 'datetime':
        return TextInputType.datetime;
      case 'email':
        return TextInputType.emailAddress;
      case 'url':
        return TextInputType.url;
      default:
        return TextInputType.text;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Return an empty container if the field is inactive or deleted
    if (!field.active || field.deleted) {
      return Container();
    }

    switch (field.type) {
      case 'text':
        TextEditingController _controller = TextEditingController();

        // if (controller.dynamicInputFieldValues.keys.contains(field.name)) {
        //   _controller.text = controller.getFieldValue(field.name) ?? '';
        // }
        _controller.text = controller.getFieldValue(field.name) ?? '';
        var textFocusNode = new FocusNode();

        return FocusScope(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child:

                /// Text form field same like shadowed text field
                //     TextFormField(
                //   controller: _controller,
                //   decoration: InputDecoration(
                //     labelText: field.label,
                //     hintText: field.hint,
                //     fillColor: Colors.white,
                //     border: TextFieldInputBorder(),
                //     contentPadding: EdgeInsets.symmetric(
                //         vertical: DropdownVerticalPadding,
                //         horizontal: TextfieldHorizontalPadding),
                //     enabledBorder: TextFieldInputBorder(),
                //     focusedBorder: TextFieldInputBorder(),
                //     focusedErrorBorder: TextFieldInputBorder(color: ErrorColor),
                //     errorBorder: TextFieldInputBorder(color: ErrorColor),
                //   ),
                //   keyboardType: _getInputType(field.dataType),
                //   // inputFormatters: inputFormatters,
                //   cursorColor: Colors.black,
                //   style: TextFieldTextStyle,
                //   onChanged: (value) {
                //     controller.updateFieldValue(field.name, value);
                //   },
                //   validator: (value) {
                //     if (field.required && (value == null || value.isEmpty)) {
                //       return 'This field is required';
                //     }
                //     if (value != null &&
                //         field.regex.isNotEmpty &&
                //         !convertToFlutterRegExp(field.regex).hasMatch(value)) {
                //       return 'Invalid format';
                //     }
                //     return null;
                //   },
                // ),
                //     ShadowedTextField(
                //   formKey: controller.formKey,
                //   formControlName: field.name,
                //   hintText: field.label,
                //   ctrl: _controller,
                //   keyboardType: _getInputType(field.dataType),
                //   inputFormatters: [
                //     FilteringTextInputFormatter.allow(
                //         convertToFlutterRegExp(field.regex)),
                //   ],
                //   onChange: (value) {
                //     controller.updateFieldValue(field.name, value);
                //   },
                //   validator: (value) {
                //     if (field.required) {
                //       FormBuilderValidators.required(context,
                //           errorText: "required".tr);
                //     }
                //     return null;
                //   },
                // ),

                /// Custom Text Field
                DynamicTextField(
              formKey: controller.formKey,
              formControlName: field.name,
              hintText: field.label,
              ctrl: _controller,
              keyboardType: _getInputType(field.dataType),
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                    convertToFlutterRegExp(r'[a-zA-Z.]')),
                // convertToFlutterRegExp(field.regex)),
              ],
              onChange: (value) {
                controller.updateFieldValue(field.name, value);
              },
              validator: (value) {
                if (field.required && (value == null || value.trim() == "")) {
                  return "required".tr;
                }
                return null;
              },
            ),
          ),
        );
      case 'select':
        TextEditingController _controller = TextEditingController();

        if (controller.dynamicInputFieldValues.keys.contains(field.name)) {
          _controller.text = controller.getFieldValue(field.name) ?? '';
        }

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Obx(() {
            final currentValue = controller.getFieldValue(field.name);
            final dropdownItems = field.options?.map((option) {
              return DropdownMenuItem<String>(
                value: option.value.toString(),
                child: Text(
                  option.name.toString(),
                  style: TextStyle(color: Colors.black),
                ),
              );
            })?.toList();

            return ShadowedDropDownField(
              ctrl: _controller,
              formControlName: field.name.toString(),
              list: dropdownItems,
              hintText: field.label,
              keyboardType: _getInputType(field.dataType),
              value: dropdownItems?.any((item) => item.value == currentValue) ==
                      true
                  ? currentValue
                  : null,
              validator: (value) {
                if (field.required) {
                  FormBuilderValidators.required(context,
                      errorText: "required".tr);
                }
              },
              onChange: (value) {
                controller.updateFieldValue(field.name, value);
              },
            );
          }),
        );
      case "noficationWidget":
        TextEditingController _controller = new TextEditingController(text: "");
        var notificationFocusNode = new FocusNode();
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Column(
            children: [
              SpaceVerticalMedium(),
              LayoutBuilder(
                builder: (BuildContext lcontext, BoxConstraints lconstraints) =>
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: BillUserType.values
                            .map((e) => ShadowedRadioButton(
                                  width: ((lconstraints.maxWidth) / 2) - 12.5,
                                  leadingImagePath: e.index == 0
                                      ? ImageConstants.USER
                                      : ImageConstants.USERS,
                                  text: "${e.toString().split('.')[1]}".tr,
                                  value: e.index,
                                  groupValue: controller.selectedBillUserType,
                                  onChange: (value) {
                                    controller
                                        .updateSelectedBillUserType(value);
                                  },
                                ))
                            .toList()),
              ),
              SpaceVerticalMedium(),
              controller.selectedBillUserType == BillUserType.Other.index
                  ? DynamicTextField(
                      formKey: controller.formKey,
                      formControlName: field.name.toString(),
                      hintText: field.label,
                      ctrl: _controller,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                      ],
                      onChange: (value) {
                        controller.updateFieldValue(field.name, value);
                      },
                      validator: (value) {
                        if (field.required &&
                            (value == null || value.trim() == ""))
                          return "required".tr;
                        else if (!AppConstants.BD_PHONE_REGEX.hasMatch(value))
                          return "invalid_phone_message".tr;
                        else
                          return null;
                      },
                    )
                  : SizedBox.shrink(),
            ],
          ),
        );

      default:
        return Container();
    }
  }
}

class CustomTextInput extends StatelessWidget {
  final String label;
  final String hint;
  final String formControlName;
  final bool enabled;
  final bool autoFocus;
  final int maxLength;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final FocusNode focusNode;
  final Function onChange;
  final Function validator;
  List<TextInputFormatter> inputFormatters;

  CustomTextInput(
      {this.label,
      this.hint,
      this.formControlName = "",
      this.enabled = true,
      this.autoFocus = false,
      this.maxLength,
      this.controller,
      this.keyboardType,
      this.focusNode,
      this.onChange,
      this.validator,
      this.inputFormatters});

  @override
  Widget build(BuildContext context) {
    return FormBuilderTextField(
      controller: controller,
      focusNode: focusNode,
      name: formControlName,
      maxLength: maxLength,
      keyboardType: keyboardType,
      cursorColor: Colors.black,
      style: TextFieldTextStyle,
      autofocus: autoFocus,
      enabled: enabled,
      readOnly: !enabled,
      onChanged: onChange,
      validator: validator,
      decoration: InputDecoration(
        // labelText: label,
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: TextFieldInputBorder(),
        contentPadding: EdgeInsets.symmetric(
            vertical: DropdownVerticalPadding,
            horizontal: TextfieldHorizontalPadding),
        enabledBorder: TextFieldInputBorder(),
        focusedBorder: TextFieldInputBorder(),
        focusedErrorBorder: TextFieldInputBorder(color: ErrorColor),
        errorBorder: TextFieldInputBorder(color: ErrorColor),
      ),
    );
    // return TextFormField(
    //   controller: controller,
    //   focusNode: focusNode,
    //   maxLength: maxLength,
    //   keyboardType: keyboardType,
    //   cursorColor: Colors.black,
    //   style: TextFieldTextStyle,
    //   autofocus: autoFocus,
    //   enabled: enabled,
    //   onChanged: onChange,
    //   validator: validator,
    //   decoration: InputDecoration(
    //     // labelText: label,
    //     hintText: hint,
    //     filled: true,
    //     fillColor: Colors.white,
    //     border: TextFieldInputBorder(),
    //     contentPadding: EdgeInsets.symmetric(
    //         vertical: DropdownVerticalPadding,
    //         horizontal: TextfieldHorizontalPadding),
    //     enabledBorder: TextFieldInputBorder(),
    //     focusedBorder: TextFieldInputBorder(),
    //     focusedErrorBorder: TextFieldInputBorder(color: ErrorColor),
    //     errorBorder: TextFieldInputBorder(color: ErrorColor),
    //   ),
    // );
  }
}

class CustomDropdownInput extends StatelessWidget {
  final String label;
  final String hint;
  final List<DropdownMenuItem<String>> list;
  final String selectedValue;
  final Function(String) onChanged;
  final bool required;

  CustomDropdownInput({
    this.label,
    this.hint,
    this.list,
    this.selectedValue,
    this.onChanged,
    this.required = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: selectedValue,
            isDense: true,
            onChanged: onChanged,
            items: list,
          ),
        ),
      ),
    );
  }
}

class DynamicForm extends StatelessWidget {
  FormController formController = Get.put(FormController());
  InstituteController controller = Get.find<InstituteController>();

  /// Function to get Text input type
  TextInputType _getInputType(String type) {
    switch (type) {
      case 'text':
        return TextInputType.text;
      case 'multiline':
        return TextInputType.multiline;
      case 'number':
        return TextInputType.number;
      case 'phone':
        return TextInputType.phone;
      case 'datetime':
        return TextInputType.datetime;
      case 'email':
        return TextInputType.emailAddress;
      case 'url':
        return TextInputType.url;
      default:
        return TextInputType.text;
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> formFields = [];

    for (var field in formController.fieldList) {
      Key key = Key(field.name);

      if (field.type == 'text') {
        formFields.add(
          Column(
            children: [
              ShadowedTextField(
                hintText: field.label,
                formKey: formController.formKey,
                formControlName: field.name,
                isError: formController.checkFieldHasError(field.name),
                ctrl: formController.controllers[field.name],
                focusNode: formController.focusNodes[field.name],
                keyboardType: _getInputType(field.dataType),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                      convertToFlutterRegExp(field.regex)),
                ],
                validator: FormBuilderValidators.compose([
                  if (field.required)
                    FormBuilderValidators.required(context,
                        errorText: "required".tr),
                  FormBuilderValidators.match(context, field.regex ?? ''),
                ]),
                // (value) {
                //   if (field.required && (value == null || value.trim() == "")) {
                //     return "required".tr;
                //   }
                //   return null;
                // },
                onChange: (value) {
                  formController.controllers[field.name].value =
                      TextEditingValue(
                          text: value,
                          selection: TextSelection(
                              baseOffset: value.length,
                              extentOffset: value.length));

                  controller.updateFieldValue(field.name, value);
                  formController.selectedValues[field.name] = value;

                  if (formController
                      .formKey.currentState.fields[field.name].hasError) {
                    formController.formKey.currentState.fields[field.name]
                        .reset();

                    // formController.formKey.currentState.fields[field.name]
                    //     .validate();
                    formController.update();
                  }
                },
              ),
              // CustomTextInput(
              //   // label: field.label,
              //   hint: field.label,
              //   controller: formController.controllers[field.name],
              //   focusNode: formController.focusNodes[field.name],
              //   keyboardType: _getInputType(field.type),
              //   inputFormatters: [
              //     FilteringTextInputFormatter.allow(
              //         convertToFlutterRegExp(field.regex)),
              //   ],
              //   validator: (value) {
              //     if (field.required && (value == null || value.trim() == "")) {
              //       return "required".tr;
              //     }
              //     return null;
              //   },
              //   onChange: (value) {
              //     formController.selectedValues[field.name] = value;
              //     print(formController.selectedValues[field.name]);
              //   },
              // ),
              SpaceVerticalMedium()
            ],
          ),
        );
      } else if (field.type == 'select') {
        final currentValue = controller.getFieldValue(field.name);
        final dropdownItems = field.options?.map((option) {
          return DropdownMenuItem<String>(
            value: option.value.toString(),
            child: Text(
              option.name.toString(),
              style: TextStyle(color: Colors.black),
            ),
          );
        })?.toList();

        // TextEditingController _controller = TextEditingController();
        formFields.add(ShadowedDropDownField(
          hintText: field.label,
          formControlName: field.name,
          isError: formController.checkFieldHasError(field.name),
          ctrl: formController.controllers[field.name],
          list: dropdownItems,
          value:
              dropdownItems?.any((item) => item.value == currentValue) == true
                  ? currentValue
                  : null,
          validator: field.required
              ? FormBuilderValidators.required(context,
                  errorText: "required".tr)
              : null,
          // (value) {
          //   if (field.required && (value == null || value.trim() == "")) {
          //     return "required".tr;
          //   }
          //   return null;
          // },
          onChange: (value) {
            controller.updateFieldValue(field.name, value);
            formController.selectedValues[field.name] = value;
            print(formController.selectedValues[field.name]);

            if (formController
                .formKey.currentState.fields[field.name].hasError) {
              // formController.formKey.currentState.fields[field.name].reset();

              formController.formKey.currentState.fields[field.name].validate();
              formController.update();
            }
          },
        )
            //   CustomDropdownInput(
            //   label: field.label,
            //   hint: field.hint,
            //   list: dropdownItems,
            //   selectedValue: formController.selectedValues[field.name],
            //   onChanged: (value) {
            //     formController.selectedValues[field.name] = value;
            //   },
            //   required: field.required,
            // )
            );
      } else if (field.type == "noficationWidget") {
        formFields.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Column(
            children: [
              SpaceVerticalMedium(),
              LayoutBuilder(
                builder: (BuildContext lcontext, BoxConstraints lconstraints) =>
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: BillUserType.values
                            .map((e) => ShadowedRadioButton(
                                  width: ((lconstraints.maxWidth) / 2) - 12.5,
                                  leadingImagePath: e.index == 0
                                      ? ImageConstants.USER
                                      : ImageConstants.USERS,
                                  text: "${e.toString().split('.')[1]}".tr,
                                  value: e.index,
                                  groupValue: controller.selectedBillUserType,
                                  onChange: (value) {
                                    controller
                                        .updateSelectedBillUserType(value);
                                  },
                                ))
                            .toList()),
              ),
              SpaceVerticalMedium(),
              controller.selectedBillUserType == BillUserType.Other.index
                  ? ShadowedTextField(
                      hintText: field.label,
                      formKey: formController.formKey,
                      formControlName: field.name,
                      isError: formController.checkFieldHasError(field.name),
                      ctrl: formController.controllers[field.name],
                      focusNode: formController.focusNodes[field.name],
                      maxLength: 11,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                      ],
                      validator: (value) {
                        if (field.required &&
                            (value == null || value.trim() == ""))
                          return "required".tr;
                        else if (!AppConstants.BD_PHONE_REGEX
                            .hasMatch(value ?? ""))
                          return "invalid_phone_message".tr;
                        else
                          return null;
                      },
                      onChange: (value) {
                        formController.controllers[field.name].value =
                            TextEditingValue(
                                text: value,
                                selection: TextSelection(
                                    baseOffset: value.length,
                                    extentOffset: value.length));

                        controller.updateFieldValue(field.name, value);
                        formController.selectedValues[field.name] = value;

                        if (formController
                            .formKey.currentState.fields[field.name].hasError) {
                          formController.formKey.currentState.fields[field.name]
                              .reset();

                          // formController.formKey.currentState.fields[field.name]
                          //     .validate();
                          formController.update();
                        }
                      },
                    )
                  // CustomTextInput(
                  //     label: field.label,
                  //     hint: field.label,
                  //     controller: formController.controllers[field.name],
                  //     focusNode: formController.focusNodes[field.name],
                  //     maxLength: 11,
                  //     keyboardType: TextInputType.phone,
                  //     // keyboardType: _getInputType(field.type),
                  //     inputFormatters: [
                  //       FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                  //     ],
                  //     validator: (value) {
                  //       if (field.required &&
                  //           (value == null || value.trim() == ""))
                  //         return "required".tr;
                  //       else if (!AppConstants.BD_PHONE_REGEX.hasMatch(value))
                  //         return "invalid_phone_message".tr;
                  //       else
                  //         return null;
                  //     },
                  //     onChange: (value) {
                  //       formController.selectedValues[field.name] = value;
                  //       print(formController.selectedValues[field.name]);
                  //     },
                  //   )
                  : SizedBox.shrink(),
            ],
          ),
        ));
      }
    }

    return SingleChildScrollView(
      child: FormBuilder(
        key: formController.formKey,
        autovalidateMode: AutovalidateMode.disabled,
        child: Column(
          children: formFields,
        ),
      ),
    );
  }
}

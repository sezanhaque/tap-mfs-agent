import 'package:agentapp/controller/dynamic_form_controller.dart';
import 'package:agentapp/controller/institute_controller.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/institute/institute_config_data_model.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/app_enums.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/bottom_widget.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:agentapp/view/commonComponents/shadowed_dropdown_field.dart';
import 'package:agentapp/view/commonComponents/shadowed_radio_button.dart';
import 'package:agentapp/view/commonComponents/shadowed_text_field.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';

class TrnsInstituteDynamicInputScreen extends StatefulWidget {
  const TrnsInstituteDynamicInputScreen({super.key, required this.fieldList});
  final List<FieldList> fieldList;

  @override
  TrnsInstituteDynamicInputScreenState createState() =>
      TrnsInstituteDynamicInputScreenState();
}

class TrnsInstituteDynamicInputScreenState
    extends State<TrnsInstituteDynamicInputScreen> {
  dynamic argumentData = Get.arguments;
  InstituteController controller = Get.find<InstituteController>();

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
              imageUrl: controller.selectedInstitute.logo!,
              placeholder: (context, url) => CircularProgressIndicator(),
              errorWidget: (context, url, error) =>
                  // Icon(Icons.error),
                  Image.asset(ImageConstants.TAP_LOGO, fit: BoxFit.contain),
            ),
            SpaceHorizontalMedium(),
            Expanded(
              child: Text(
                controller.selectedInstitute.name!,
                textAlign: TextAlign.start,
                style: TextStyle(fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE),
              ),
            ),
          ],
        ),
        SpaceVerticalSmall(),
        Container(height: .2, color: SubTextColor),
      ],
    );
  }

  void onNextTap() {
    if (Get.find<DynamicFormController>().formKey.currentState!.validate()) {
      controller.fetchInstitutionPreviewPayment();
    }
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<InstituteController>(
        initState: (_) async {
          controller.fieldList = argumentData[0]['fieldList'];

          // Sort the fieldList by sequence
          controller.fieldList.sort((a, b) => a.sequence.compareTo(b.sequence));
          controller.initializeFieldValues(controller.fieldList);
          controller.selectedBillUserType = BillUserType.Self.index;
        },
        builder: (controller) {
          return Scaffold(
            appBar: CustomAppBar(title: "institution_bill".tr),
            body: Padding(
              padding: EdgeInsets.only(
                left: AppLeftPadding,
                right: AppRightPadding,
                top: 30,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  titleBarUnderline(controller),
                  SpaceVerticalMedium(),
                  Expanded(
                    child: controller.fieldList.isEmpty
                        ? Center(child: Text("data_not_found".tr))
                        : DynamicForm(controller: controller),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: BottomWidget(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    bottom: SizeConfig.screenHeight! * FooterTextPadding,
                  ),
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return Center(child: CircularProgressIndicator());
                    }
                    return FooterButton(title: 'next'.tr, onPress: onNextTap);
                  }),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class DynamicForm extends StatelessWidget {
  final InstituteController controller;

  const DynamicForm({super.key, required this.controller});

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
    final DynamicFormController formController = Get.put(
      DynamicFormController(fieldList: controller.fieldList),
    );
    List<Widget> formFields = [];

    for (var field in formController.fieldList) {
      // Return an empty container if the field is inactive or deleted
      if (!field.active || field.deleted) {
        return Container();
      }

      if (field.type == enumToString(value: FIELD_TYPES.text)) {
        formFields.add(
          Column(
            children: [
              ShadowedTextField(
                // formKey: formController.formKey,
                // isError: formController.checkFieldHasError(field.name),
                hintText: field.label,
                formControlName: field.name,
                ctrl: formController.controllers[field.name],
                focusNode: formController.focusNodes[field.name],
                keyboardType: _getInputType(field.dataType),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    convertToFlutterRegExp(field.regex),
                  ),
                ],
                validator: FormBuilderValidators.compose([
                  if (field.required)
                    FormBuilderValidators.required(errorText: "required".tr),
                  FormBuilderValidators.match(
                    convertToFlutterRegExp(field.regex),
                  ),
                ]),
                onChange: (value) {
                  formController.controllers[field.name]!.value =
                      TextEditingValue(
                        text: value,
                        selection: TextSelection(
                          baseOffset: value.length,
                          extentOffset: value.length,
                        ),
                      );

                  controller.updateFieldValue(field.name, value);

                  if (formController
                      .formKey
                      .currentState!
                      .fields[field.name]!
                      .hasError) {
                    formController.formKey.currentState!.fields[field.name]!
                        .validate();
                    formController.update();
                  }
                },
              ),
              SpaceVerticalMedium(),
            ],
          ),
        );
      } else if (field.type == enumToString(value: FIELD_TYPES.select)) {
        final currentValue = controller.getFieldValue(field.name);
        final dropdownItems = field.options.map((option) {
          return DropdownMenuItem<String>(
            value: option.value.toString(),
            child: Text(
              option.name.toString(),
              style: TextStyle(color: Colors.black),
            ),
          );
        }).toList();

        formFields.add(
          Column(
            children: [
              ShadowedDropDownField(
                hintText: field.label,
                formControlName: field.name,
                isError: formController.checkFieldHasError(field.name),
                ctrl: formController.controllers[field.name],
                list: dropdownItems,
                value:
                    dropdownItems.any((item) => item.value == currentValue) ==
                        true
                    ? currentValue
                    : null,
                validator: field.required
                    ? FormBuilderValidators.required(errorText: "required".tr)
                    : null,
                onChange: (value) {
                  controller.updateFieldValue(field.name, value);

                  if (formController
                      .formKey
                      .currentState!
                      .fields[field.name]!
                      .hasError) {
                    formController.formKey.currentState!.fields[field.name]!
                        .validate();
                    formController.update();
                  }
                },
              ),
              SpaceVerticalMedium(),
            ],
          ),
        );
      } else if (field.type ==
          enumToString(value: FIELD_TYPES.noficationWidget)) {
        formFields.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Column(
              children: [
                // SpaceVerticalMedium(),
                LayoutBuilder(
                  builder:
                      (BuildContext lcontext, BoxConstraints lconstraints) =>
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: BillUserType.values
                                .map(
                                  (e) => ShadowedRadioButton(
                                    width: ((lconstraints.maxWidth) / 2) - 12.5,
                                    leadingImagePath: e.index == 0
                                        ? ImageConstants.USER
                                        : ImageConstants.USERS,
                                    text: e.toString().split('.')[1].tr,
                                    value: e.index,
                                    groupValue: controller.selectedBillUserType,
                                    onChange: (value) => controller
                                        .updateSelectedBillUserType(value),
                                  ),
                                )
                                .toList(),
                          ),
                ),
                SpaceVerticalMedium(),
                controller.selectedBillUserType == BillUserType.Other.index
                    ? ShadowedTextField(
                        // formKey: formController.formKey,
                        // isError: formController.checkFieldHasError(field.name),
                        hintText: field.label,
                        formControlName: field.name,
                        ctrl: formController.controllers[field.name],
                        focusNode: formController.focusNodes[field.name],
                        maxLength: 11,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                        ],
                        validator: (value) {
                          if (field.required &&
                              (value == null || value.trim() == "")) {
                            return "required".tr;
                          } else if (!AppConstants.BD_PHONE_REGEX.hasMatch(
                            value ?? "",
                          )) {
                            return "invalid_phone_message".tr;
                          } else {
                            return null;
                          }
                        },
                        onChange: (value) {
                          formController.controllers[field.name]!.value =
                              TextEditingValue(
                                text: value,
                                selection: TextSelection(
                                  baseOffset: value.length,
                                  extentOffset: value.length,
                                ),
                              );

                          controller.updateFieldValue(field.name, value);

                          if (formController
                              .formKey
                              .currentState!
                              .fields[field.name]!
                              .hasError) {
                            formController
                                .formKey
                                .currentState!
                                .fields[field.name]!
                                .validate();
                            formController.update();
                          }
                        },
                      )
                    : SizedBox.shrink(),
              ],
            ),
          ),
        );
      }
    }

    return SingleChildScrollView(
      child: FormBuilder(
        key: formController.formKey,
        autovalidateMode: AutovalidateMode.disabled,
        child: Column(children: formFields),
      ),
    );
  }
}

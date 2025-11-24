import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';

import '../../../../controller/army_recrt_fees_controller.dart';
import '../../../../helper/size_config.dart';
import '../../../../helper/ui_utils.dart';
import '../../../../util/app_constants.dart';
import '../../../../util/image_constants.dart';
import '../../../commonComponents/bottom_widget.dart';
import '../../../commonComponents/custom_app_bar.dart';
import '../../../commonComponents/footer_button.dart';
import '../../../commonComponents/shadowed_radio_button.dart';
import '../../../commonComponents/shadowed_text_field.dart';
import '../../../commonComponents/transaction_common_widgets.dart';
import '../trns_helper.dart';

class ArmyRecrtFeesInputScreen extends StatefulWidget {
  const ArmyRecrtFeesInputScreen({super.key});

  @override
  ArmyRecrtFeesInputScreenState createState() =>
      ArmyRecrtFeesInputScreenState();
}

class ArmyRecrtFeesInputScreenState extends State<ArmyRecrtFeesInputScreen> {
  @override
  void initState() {
    super.initState();

    ArmyRecrtFeesController.to.clearInputScreenValues();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return SafeArea(
      child: GetBuilder<ArmyRecrtFeesController>(
        builder: (controller) => Scaffold(
          appBar: CustomAppBar(title: 'recruitment'.tr),
          body: Padding(
            padding: EdgeInsets.only(
              left: AppLeftPadding,
              right: AppRightPadding,
              top: UtilityBillTopPadding,
            ),
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  serviceTitleBarUnderline(
                    title:
                        controller.selectedArmyRecrtFees.circularName ?? 'N/A',
                    logo: controller.selectedArmyRecrtFees.logo ?? '',
                  ),
                  SpaceVerticalMedium(),
                  SingleChildScrollView(
                    physics: BouncingScrollPhysics(),
                    child: FormBuilder(
                      key: controller.formKey,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Application Code Input
                          ShadowedTextField(
                            formKey: controller.formKey,
                            isError: controller.checkFieldHasError(
                              formControlName: "applicationCode",
                            ),
                            hintText: "application_code".tr,
                            formControlName: "applicationCode",
                            ctrl: controller.applicationCodeController,
                            focusNode: controller.applicationCodeFocusNode,
                            keyboardType: TextInputType.text,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[a-zA-Z0-9]'),
                              ),
                            ],
                            validator: FormBuilderValidators.compose([
                              FormBuilderValidators.required(
                                errorText: "required".tr,
                              ),
                              FormBuilderValidators.match(
                                RegExp(r'[a-zA-Z0-9]'),
                                errorText: "invalid_application_code".tr,
                              ),
                            ]),
                            onChange: (value) =>
                                controller.onApplicationCodeChange(value),
                          ),
                          SpaceVerticalMedium(),

                          // Bill User Type Selection
                          LayoutBuilder(
                            builder:
                                (
                                  BuildContext lcontext,
                                  BoxConstraints lconstraints,
                                ) => Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: BillUserType.values
                                      .map(
                                        (e) => ShadowedRadioButton(
                                          width:
                                              ((lconstraints.maxWidth) / 2) -
                                              12.5,
                                          leadingImagePath: e.index == 0
                                              ? ImageConstants.USER
                                              : ImageConstants.USERS,
                                          text: e.toString().split('.')[1].tr,
                                          value: e.index,
                                          groupValue:
                                              controller.selectedBillUserType,
                                          onChange: (value) => controller
                                              .updateSelectedBillUserType(
                                                value,
                                              ),
                                        ),
                                      )
                                      .toList(),
                                ),
                          ),
                          SpaceVerticalMedium(),
                          controller.selectedBillUserType ==
                                  BillUserType.Other.index
                              ? ShadowedTextField(
                                  hintText: "notification_number".tr,
                                  formControlName: "notificationNumber",
                                  ctrl: controller.notificationNumberController,
                                  focusNode:
                                      controller.notificationNumberFocusNode,
                                  maxLength: 11,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                      RegExp(r'[0-9]'),
                                    ),
                                  ],
                                  validator: (value) {
                                    if (value == null || value.trim() == "") {
                                      return "required".tr;
                                    } else if (!AppConstants.BD_PHONE_REGEX
                                        .hasMatch(value ?? "")) {
                                      return "invalid_phone_message".tr;
                                    } else {
                                      return null;
                                    }
                                  },
                                  onChange: (value) => controller
                                      .onNotificationNumberChange(value),
                                )
                              : SizedBox.shrink(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: BottomWidget(
            children: [
              Padding(
                padding: EdgeInsets.only(
                  bottom: SizeConfig.screenHeight! * FooterTextPadding,
                ),
                child: Obx(() {
                  return controller.isButtonLoading.value
                      ? Center(child: CircularProgressIndicator())
                      : FooterButton(
                          title: "next_step".tr,
                          onPress: controller.onInputScreenNextTap,
                        );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

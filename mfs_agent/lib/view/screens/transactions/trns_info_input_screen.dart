import 'package:agentapp/controller/trns_controller.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/date_time_util.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/bottom_widget.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:agentapp/view/commonComponents/shadowed_dropdown_field.dart';
import 'package:agentapp/view/commonComponents/shadowed_radio_button.dart';
import 'package:agentapp/view/commonComponents/shadowed_text_field.dart';
import 'package:agentapp/view/screens/home/qr_reader_screen.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

class TrnsPayInfoInputScreen extends StatelessWidget {
  List<Widget> nidHeaderInfo() => [
        Text(
          "nid_fees".tr,
          style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
        ),
        SvgPicture.asset(
          ImageConstants.nidSvg,
          height: 23,
          fit: BoxFit.fitHeight,
          color: PrimaryColor,
        ),
      ];

  List<Widget> companyHeaderInfo(TrnsController controller) => [
        Text(
          "to".tr + ': ',
          style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
        ),
        SpaceHorizontalMedium(),
        Expanded(
          child: Text(
            controller.selectedCompany!.description!,
            style: TextStyle(color: SubTextColor),
          ),
        ),
        SpaceHorizontalMedium(),
        Container(
          child: Image.network(controller.selectedCompany!.iconSource!,
              height: 40, width: 40, fit: BoxFit.contain),
        ),
      ];

  List<Widget> cashInHeaderInfo() => [SizedBox.shrink()];
  List<Widget> merchantPaymentHeaderInfo() => [SizedBox.shrink()];

  List<Widget> PalliBidyutHeaderInfo(TrnsController controller) => [
        Container(
          // constraints: BoxConstraints(maxWidth: 250.0, minHeight: 50.0),
          height: 60.0,
          width: 330.0,
          margin: EdgeInsets.all(10),
          child: ElevatedButton(
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.all<Color>(BtnTextColor),
              shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                RoundedRectangleBorder(
                  side: BorderSide(color: COLOR_INPUT_TEXT),
                ),
              ),
            ),
            onPressed: () {},
            child: Padding(
              padding: EdgeInsets.all(0),
              child: Container(
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      'new_bill'.tr,
                      style: TextStyle(
                        fontSize: 15,
                        color: COLOR_INPUT_TEXT,
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward,
                      color: PrimaryColor,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Text(
        //   "to".tr + ': ',
        //   style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
        // ),
        // SpaceHorizontalMedium(),
        // Expanded(
        //   child: Text(
        //     controller.selectedCompany.description,
        //     style: TextStyle(color: SubTextColor),
        //   ),
        // ),
        // SpaceHorizontalMedium(),
        // Container(
        //   child: Image.network(controller.selectedCompany.iconSource,
        //       height: 40, width: 40, fit: BoxFit.contain),
        // ),
      ];

  Widget getHeaderInfo(controller) {
    List<Widget> contents = [];
    if ((int.parse(Get.parameters['trnsType']!) == TrnsType.NIDFees.index)) {
      contents = nidHeaderInfo();
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.CashIn.index)) {
      contents = cashInHeaderInfo();
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.Institution.index)) {
      contents = companyHeaderInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.Insurance.index)) {
      contents = companyHeaderInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.DPDCPostPaid.index)) {
      contents = companyHeaderInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.DPDCPrePaid.index)) {
      contents = companyHeaderInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.DESCOPrePaid.index)) {
      contents = companyHeaderInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.DESCOPostPaid.index)) {
      contents = companyHeaderInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.NESCOPrepaid.index)) {
      contents = companyHeaderInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.NESCOPostpaid.index)) {
      contents = companyHeaderInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
            TrnsType.REBPrepaid.index) ||
        (int.parse(Get.parameters['trnsType']!) ==
            TrnsType.REBPostpaid.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.REBJ.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.REBF.index)) {
      contents = companyHeaderInfo(controller);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.MerchantPayment.index)) {
      contents = merchantPaymentHeaderInfo();
    } else if ((int.parse(Get.parameters['trnsType']!) ==
            TrnsType.WASADE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.WASAKE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.BAKHRE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.WZPDCE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.JALGE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.KGDCL.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.PASGE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.LNTXE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.BPDBPR.index)) {
      contents = companyHeaderInfo(controller);
    }
    return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: contents);
  }

  Widget nidFormFields(TrnsController controller, context) => Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShadowedTextField(
            isError: controller.checkFieldHasError('nidNumber'),
            formControlName: 'nidNumber',
            validator: (value) {
              if (value == null || value.trim() == "")
                return "required".tr;
              else
                return null;
            },
            onChange: (val) {
              if (controller
                  .formKey.currentState!.fields['nidNumber']!.hasError) {
                controller.formKey.currentState!.fields['nidNumber']!.reset();
                controller.formKey.currentState!.fields['nidNumber']!
                    .didChange(val);
                controller.update();
              }
            },
            ctrl: controller.nidNumberTextController,
            hintText: "nid_number".tr,
          ),
          SpaceVerticalMedium(),
          ShadowedDropDownField(
            value: controller.selectedCorrectionType == null
                ? null
                : controller.selectedCorrectionType!.id.toString(),
            validator: FormBuilderValidators.required(errorText: "required".tr),
            onChange: (val) {
              controller.updateCorrectionType(int.parse(val));

              if (controller.formKey.currentState!
                  .fields['serviceTypeSelector']!.hasError) {
                controller.formKey.currentState!.fields['serviceTypeSelector']!
                    .reset();
                controller.formKey.currentState!.fields['serviceTypeSelector']!
                    .didChange(val);
                controller.update();
              }
            },
            formControlName: 'serviceTypeSelector',
            // value: regController.regOtherInfo.shopType,
            list: List<DropdownMenuItem<String>>.from(controller.getNidServices!
                .map((item) => DropdownMenuItem<String>(
                      value: item.id.toString(),
                      child: Text(
                        item.description!,
                        style: TextStyle(color: Colors.black),
                      ),
                    ))),
            hintText: 'correction_type'.tr,
            keyboardType: TextInputType.name,
          ),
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
                                controller.updateSelectedBillUserType(value);
                              },
                            ))
                        .toList()),
          ),
          SpaceVerticalMedium(),
          controller.selectedBillUserType == BillUserType.Other.index
              ?
              // SizedBox.shrink()
              ShadowedTextField(
                  isError: controller.checkFieldHasError('notificationNumber'),
                  formControlName: 'notificationNumber',
                  maxLength: 11,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                  ],
                  onChange: (val) {
                    if (controller.formKey.currentState!
                        .fields['notificationNumber']!.hasError) {
                      controller
                          .formKey.currentState!.fields['notificationNumber']!
                          .reset();
                      controller
                          .formKey.currentState!.fields['notificationNumber']!
                          .didChange(val);
                      controller.update();
                    }
                  },
                  validator: (value) {
                    if (value == null || value.trim() == "")
                      return "required".tr;
                    else if (!AppConstants.BD_PHONE_REGEX.hasMatch(value))
                      return "invalid_phone_message".tr;
                    else
                      return null;
                  },
                  ctrl: controller.recipientPhoneNumberController,
                  hintText: "notification_number".tr,
                )
              : SizedBox.shrink(),
        ],
      );

  formFieldOnChange(String value, String formControlName) {
    TrnsController controller = Get.find<TrnsController>();
    if (controller.formKey.currentState!.fields[formControlName]!.hasError) {
      controller.formKey.currentState!.fields[formControlName]!.reset();
      controller.formKey.currentState!.fields[formControlName]!
          .didChange(value);
      controller.update();
    }
  }

  Widget cashInFormFields(TrnsController controller, context) => Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpaceVerticalMedium(),
          ShadowedTextField(
            suffixIconPath: ImageConstants.PERSON,
            isError: controller.checkFieldHasError('notificationNumber'),
            formControlName: 'notificationNumber',
            maxLength: 11,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
              // FilteringTextInputFormatter.allow(
              //     RegExp(r'(^(\+8801|8801|01|008801))[1|3-9]{1}(\d){8}')),
            ],
            onChange: (val) {
              controller.recipientPhoneNumberController.value =
                  TextEditingValue(
                      text: val,
                      selection: TextSelection(
                          baseOffset: val.length, extentOffset: val.length));
              if (controller.formKey.currentState!.fields['notificationNumber']!
                  .hasError) {
                controller.formKey.currentState!.fields['notificationNumber']!
                    .reset();
                controller.update();
              }
            },
            validator: (value) {
              if (value == null || value.trim() == "") {
                return "required".tr;
              } else if (!AppConstants.BD_PHONE_REGEX.hasMatch(value)) {
                return "invalid_phone_message".tr;
              } else
                return null;
            },
            ctrl: controller.recipientPhoneNumberController,
            hintText: "customer_mobile_number".tr,
          ),

          /// TODO: Resume QR code scanner for cash in transactions when QR Code feature is available for customer.
          // SpaceVerticalExtraLarge(),
          // Center(
          //   child: Text(
          //     "or".tr,
          //     style: TextStyle(color: SubTextColor),
          //     textAlign: TextAlign.center,
          //   ),
          // ),
          // SpaceVerticalExtraLarge(),
          // Container(
          //   alignment: Alignment(0, 0),
          //   height: 163,
          //   child: GestureDetector(
          //       onTap: () async => await onCashInQRCodeTap(controller),
          //       child: SvgPicture.asset(
          //         ImageConstants.scan_qr,
          //         fit: BoxFit.scaleDown,
          //       )),
          // ),
          // SpaceVerticalMedium(),
          // Center(
          //   child: Text(
          //     "scan_qr_code".tr,
          //     textAlign: TextAlign.center,
          //   ),
          // ),
        ],
      );

  /// On Merchant QR Code Tap
  Future<void> onMerchantQRCodeTap(TrnsController controller) async {
    var scanQR = () async {
      // Get.back();

      await Get.to(QrReaderScreen())?.then((link) async {
        print("Link: $link");
        if (link.contains(AppConstants.APP_DOMAIN)) {
          await controller.fetchMerchant(link: link).then((isFetched) {
            if (isFetched) {
              Get.toNamed(RouteHelper.getTrnsAmountInputScreen(
                  int.parse(Get.parameters['trnsType']!)));
            }
          });
        } else {
          showMessageDialog(
              isError: true,
              isDismissible: true,
              onClose: () {},
              bodyContent: Text("please_enter_valid_qr_code".tr,
                  textAlign: TextAlign.center),
              footerContent: Text(
                'back'.tr,
                style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
              ),
              footerBgColor: ErrorColor,
              footerWidgetOnTap: () => Get.back());
        }
      });
      controller.update();
    };

    try {
      final PermissionStatus cameraPermission = await Permission.camera.status;

      if (cameraPermission.isGranted) {
        scanQR();
      } else {
        /// Else Request Camera Permission
        getCameraDisclosure(onAccept: () async {
          var status = await Permission.camera.request();

          if (status.isGranted) {
            Get.back();
            scanQR();
          } else if (status.isDenied) {
            Get.back();
            showSnackBar(
                message: "camera_permission_denied".tr,
                type: SnackbarType.Failed.index,
                position: SnackPosition.TOP);
          } else if (status.isPermanentlyDenied) {
            Get.back();
            showSnackBar(
                message: "camera_permission_permanently_denied".tr,
                type: SnackbarType.Failed.index,
                position: SnackPosition.TOP);
          } else {
            Get.back();
          }
        });
      }
    } catch (e) {
      print("Error requesting camera permission: $e");
      showSnackBar(
          message: "error_requesting_permission".tr,
          type: SnackbarType.Failed.index,
          position: SnackPosition.TOP);
    }
  }

  Widget institutionFormFields(TrnsController controller, context) => Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpaceVerticalMedium(),
          ShadowedTextField(
            formKey: controller.formKey,
            keyboardType: TextInputType.text,
            isError: controller.checkFieldHasError('recipientId'),
            formControlName: 'recipientId',
            validator: (value) {
              if (value == null || value.trim() == "")
                return "required".tr;
              else
                return null;
            },
            ctrl: controller.customerNumberController,
            hintText: "student_id".tr,
          ),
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
                                controller.updateSelectedBillUserType(value);
                              },
                            ))
                        .toList()),
          ),
          SpaceVerticalMedium(),
          controller.selectedBillUserType == BillUserType.Other.index
              ?
              // SizedBox.shrink()
              ShadowedTextField(
                  isError: controller.checkFieldHasError('notificationNumber'),
                  formControlName: 'notificationNumber',
                  maxLength: 11,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                  ],
                  onChange: (val) {
                    controller.recipientPhoneNumberController.value =
                        TextEditingValue(
                            text: val,
                            selection: TextSelection(
                                baseOffset: val.length,
                                extentOffset: val.length));
                    if (controller.formKey.currentState!
                        .fields['notificationNumber']!.hasError) {
                      controller
                          .formKey.currentState!.fields['notificationNumber']!
                          .reset();
                      controller.update();
                    }
                  },
                  validator: (value) {
                    if (value == null || value.trim() == "")
                      return "required".tr;
                    else if (!AppConstants.BD_PHONE_REGEX.hasMatch(value))
                      return "invalid_phone_message".tr;
                    else
                      return null;
                  },
                  ctrl: controller.recipientPhoneNumberController,
                  hintText: "notification_number".tr,
                )
              : SizedBox.shrink(),
        ],
      );

  Widget insuranceFormFields(TrnsController controller, context) => Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpaceVerticalMedium(),
          ShadowedTextField(
            keyboardType: TextInputType.text,
            isError: controller.checkFieldHasError('policyNumber'),
            formControlName: 'policyNumber',
            onChange: (val) {
              controller.policyNumberController.value = TextEditingValue(
                  text: val,
                  selection: TextSelection(
                      baseOffset: val.length, extentOffset: val.length));
              if (controller
                  .formKey.currentState!.fields['policyNumber']!.hasError) {
                controller.formKey.currentState!.fields['policyNumber']!
                    .reset();
                controller.update();
              }
            },
            validator: (value) {
              if (value == null || value.trim() == "")
                return "required".tr;
              else
                return null;
            },
            ctrl: controller.policyNumberController,
            hintText: "policy_number".tr,
          ),
          SpaceVerticalMedium(),
          controller.selectedCompany!.code == 'MA'
              ? Column(
                  children: [
                    ShadowedDropDownField(
                      value: controller.selectedPolicyType,
                      validator: FormBuilderValidators.required(
                          errorText: "required".tr),
                      onChange: (val) {
                        controller.selectedPolicyType = (val);
                      },
                      formControlName: 'policyType',
                      // value: regController.regOtherInfo.shopType,
                      list: List<DropdownMenuItem<String>>.from(
                          AppConstants.MAPolicyTypes.map(
                              (item) => DropdownMenuItem<String>(
                                    value: item,
                                    child: Text(
                                      item,
                                      style: TextStyle(color: Colors.black),
                                    ),
                                  ))),
                      hintText: "types_of_payment".tr,
                      keyboardType: TextInputType.name,
                    ),
                    SpaceVerticalMedium(),
                  ],
                )
              : SizedBox.shrink(),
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
                                controller.updateSelectedBillUserType(value);
                              },
                            ))
                        .toList()),
          ),
          SpaceVerticalMedium(),
          controller.selectedBillUserType == BillUserType.Other.index
              ?
              // SizedBox.shrink()
              ShadowedTextField(
                  isError: controller.checkFieldHasError('notificationNumber'),
                  formControlName: 'notificationNumber',
                  maxLength: 11,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                  ],
                  onChange: (val) {
                    controller.recipientPhoneNumberController.value =
                        TextEditingValue(
                            text: val,
                            selection: TextSelection(
                                baseOffset: val.length,
                                extentOffset: val.length));
                    if (controller.formKey.currentState!
                        .fields['notificationNumber']!.hasError) {
                      controller
                          .formKey.currentState!.fields['notificationNumber']!
                          .reset();
                      controller.update();
                    }
                  },
                  validator: (value) {
                    if (value == null || value.trim() == "")
                      return "required".tr;
                    else if (!AppConstants.BD_PHONE_REGEX.hasMatch(value))
                      return "invalid_phone_message".tr;
                    else
                      return null;
                  },
                  ctrl: controller.recipientPhoneNumberController,
                  hintText: "notification_number".tr,
                )
              : SizedBox.shrink(),
        ],
      );

  Widget DPDCPostPaidFormFields(TrnsController controller, context) => Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpaceVerticalMedium(),
          ShadowedTextField(
            maxLength: 40,
            formKey: controller.formKey,
            keyboardType: TextInputType.number,
            formControlName: 'customerNumber',
            validator: (value) {
              if (value == null || value.trim() == "")
                return "required".tr;
              else if (value.length > 40)
                return "not_greater_than".trArgs(['40']);
              else
                return null;
            },
            ctrl: controller.customerNumberController,
            hintText: "customer_number".tr,
          ),
          SpaceVerticalMedium(),
          ShadowedDropDownField(
            value: controller.DPDCPostPaidBillMonth == ''
                ? null
                : controller.DPDCPostPaidBillMonth,
            validator: FormBuilderValidators.required(errorText: "required".tr),
            onChange: (value) {
              controller.DPDCPostPaidBillMonth = value;

              if (controller.formKey.currentState!
                  .fields['serviceTypeSelector']!.hasError) {
                controller.formKey.currentState!.fields['serviceTypeSelector']!
                    .reset();
                controller.formKey.currentState!.fields['serviceTypeSelector']!
                    .didChange(value);
                controller.update();
              }
            },
            formControlName: 'serviceTypeSelector',
            list: controller.getDPDCBillMonths(),
            hintText: 'bill_month'.tr,
            keyboardType: TextInputType.name,
          ),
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
                                controller.updateSelectedBillUserType(value);
                              },
                            ))
                        .toList()),
          ),
          SpaceVerticalMedium(),
          controller.selectedBillUserType == BillUserType.Other.index
              ?
              // SizedBox.shrink()
              ShadowedTextField(
                  isError: controller.checkFieldHasError('notificationNumber'),
                  formControlName: 'notificationNumber',
                  maxLength: 11,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                  ],
                  onChange: (val) {
                    controller.recipientPhoneNumberController.value =
                        TextEditingValue(
                            text: val,
                            selection: TextSelection(
                                baseOffset: val.length,
                                extentOffset: val.length));
                    if (controller.formKey.currentState!
                        .fields['notificationNumber']!.hasError) {
                      controller
                          .formKey.currentState!.fields['notificationNumber']!
                          .reset();
                      controller.update();
                    }
                  },
                  validator: (value) {
                    if (value == null || value.trim() == "")
                      return "required".tr;
                    else if (!AppConstants.BD_PHONE_REGEX.hasMatch(value))
                      return "invalid_phone_message".tr;
                    else
                      return null;
                  },
                  ctrl: controller.recipientPhoneNumberController,
                  hintText: "notification_number".tr,
                )
              : SizedBox.shrink(),
        ],
      );

  // DPDC Prepaid Form Fields
  Widget DPDCPrePaidFormFields(TrnsController controller, context) => Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpaceVerticalMedium(),

          /// Meter Number Text Field
          ShadowedTextField(
            formKey: controller.formKey,
            keyboardType: TextInputType.text,
            formControlName: 'customerNumber',
            ctrl: controller.customerNumberController,
            hintText: "customer_number".tr,
            onChange: (val) {
              controller.customerNumberController.value = TextEditingValue(
                  text: val,
                  selection: TextSelection(
                      baseOffset: val.length, extentOffset: val.length));
              if (controller
                  .formKey.currentState!.fields['customerNumber']!.hasError) {
                controller.formKey.currentState!.fields['customerNumber']!
                    .reset();
                controller.update();
              }
            },
            validator: (value) {
              if (value == null || value.trim() == "")
                return "required".tr;
              else if (value.length > 15)
                return "not_greater_than".trArgs(["15"]);
              else
                return null;
            },
          ),
          SpaceVerticalMedium(),

          // Account Number
          // ShadowedTextField(
          //   formControlName: 'mobileNumberInput',
          //   maxLength: 11,
          //   ctrl: controller.ekPayMobileNumberController,
          //   hintText: 'account_number'.tr,
          //   keyboardType: TextInputType.number,
          //   isError: controller.checkFieldHasError('mobileNumberInput'),
          //   inputFormatters: [
          //     FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
          //   ],
          //   onChange: (value) {
          //     controller.ekPayMobileNumberController.value = TextEditingValue(
          //         text: value,
          //         selection: TextSelection(
          //             baseOffset: value.length, extentOffset: value.length));
          //     if (controller
          //         .formKey.currentState.fields['mobileNumberInput'].hasError) {
          //       controller.formKey.currentState.fields['mobileNumberInput']
          //           .reset();
          //       controller.update();
          //     }
          //   },
          //   validator: (value) {
          //     if (value == null || value.trim() == "")
          //       return "required".tr;
          //     else if (!AppConstants.BD_PHONE_REGEX.hasMatch(value))
          //       return "invalid_phone_message".tr;
          //     else
          //       return null;
          //   },
          // ),
          // SpaceVerticalMedium(),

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
                                controller.updateSelectedBillUserType(value);
                              },
                            ))
                        .toList()),
          ),
          SpaceVerticalMedium(),
          controller.selectedBillUserType == BillUserType.Other.index
              ?

              /// Notification Type Field
              ShadowedTextField(
                  formControlName: 'notificationNumber',
                  maxLength: 11,
                  ctrl: controller.recipientPhoneNumberController,
                  hintText: "notification_number".tr,
                  keyboardType: TextInputType.number,
                  isError: controller.checkFieldHasError('notificationNumber'),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                  ],
                  onChange: (val) {
                    controller.recipientPhoneNumberController.value =
                        TextEditingValue(
                            text: val,
                            selection: TextSelection(
                                baseOffset: val.length,
                                extentOffset: val.length));
                    if (controller.formKey.currentState!
                        .fields['notificationNumber']!.hasError) {
                      controller
                          .formKey.currentState!.fields['notificationNumber']!
                          .reset();
                      controller.update();
                    }
                  },
                  validator: (value) {
                    if (value == null || value.trim() == "")
                      return "required".tr;
                    else if (!AppConstants.BD_PHONE_REGEX.hasMatch(value))
                      return "invalid_phone_message".tr;
                    else
                      return null;
                  },
                )
              : SizedBox.shrink(),
        ],
      );

  Widget DESCOPrePaidFormFields(TrnsController controller, context) => Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpaceVerticalMedium(),
          ShadowedTextField(
            formKey: controller.formKey,
            keyboardType: TextInputType.text,
            formControlName: 'meterNumber',
            validator: (value) {
              if (value == null || value.trim() == "")
                return "required".tr;
              else
                return null;
            },
            ctrl: controller.customerNumberController,
            hintText: "account_number".tr,
          ),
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
                                controller.updateSelectedBillUserType(value);
                              },
                            ))
                        .toList()),
          ),
          SpaceVerticalMedium(),
          controller.selectedBillUserType == BillUserType.Other.index
              ?
              // SizedBox.shrink()
              ShadowedTextField(
                  isError: controller.checkFieldHasError('notificationNumber'),
                  formControlName: 'notificationNumber',
                  maxLength: 11,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                  ],
                  onChange: (val) {
                    controller.recipientPhoneNumberController.value =
                        TextEditingValue(
                            text: val,
                            selection: TextSelection(
                                baseOffset: val.length,
                                extentOffset: val.length));
                    if (controller.formKey.currentState!
                        .fields['notificationNumber']!.hasError) {
                      controller
                          .formKey.currentState!.fields['notificationNumber']!
                          .reset();
                      controller.update();
                    }
                  },
                  validator: (value) {
                    if (value == null || value.trim() == "")
                      return "required".tr;
                    else if (!AppConstants.BD_PHONE_REGEX.hasMatch(value))
                      return "invalid_phone_message".tr;
                    else
                      return null;
                  },
                  ctrl: controller.recipientPhoneNumberController,
                  hintText: "notification_number".tr,
                )
              : SizedBox.shrink(),
        ],
      );

  Widget DESCOPostPaidFormFields(TrnsController controller, context) => Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpaceVerticalMedium(),
          ShadowedTextField(
            formKey: controller.formKey,
            keyboardType: TextInputType.text,
            formControlName: 'meterNumber',
            validator: (value) {
              if (value == null || value.trim() == "")
                return "required".tr;
              else
                return null;
            },
            ctrl: controller.customerNumberController,
            hintText: "bill_number".tr,
          ),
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
                                controller.updateSelectedBillUserType(value);
                              },
                            ))
                        .toList()),
          ),
          SpaceVerticalMedium(),
          controller.selectedBillUserType == BillUserType.Other.index
              ?
              // SizedBox.shrink()
              ShadowedTextField(
                  isError: controller.checkFieldHasError('notificationNumber'),
                  formControlName: 'notificationNumber',
                  maxLength: 11,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                  ],
                  onChange: (val) {
                    controller.recipientPhoneNumberController.value =
                        TextEditingValue(
                            text: val,
                            selection: TextSelection(
                                baseOffset: val.length,
                                extentOffset: val.length));
                    if (controller.formKey.currentState!
                        .fields['notificationNumber']!.hasError) {
                      controller
                          .formKey.currentState!.fields['notificationNumber']!
                          .reset();
                      controller.update();
                    }
                  },
                  validator: (value) {
                    if (value == null || value.trim() == "")
                      return "required".tr;
                    else if (!AppConstants.BD_PHONE_REGEX.hasMatch(value))
                      return "invalid_phone_message".tr;
                    else
                      return null;
                  },
                  ctrl: controller.recipientPhoneNumberController,
                  hintText: "notification_number".tr,
                )
              : SizedBox.shrink(),
        ],
      );

  Widget REBPrepaidFormFields(TrnsController controller, context) => Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpaceVerticalMedium(),
          ShadowedTextField(
            formKey: controller.formKey,
            keyboardType: TextInputType.text,
            formControlName: 'meterNumber',
            validator: (value) {
              if (value == null || value.trim() == "")
                return "required".tr;
              else
                return null;
            },
            ctrl: controller.customerNumberController,
            hintText: "meter_number".tr,
          ),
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
                                controller.updateSelectedBillUserType(value);
                              },
                            ))
                        .toList()),
          ),
          SpaceVerticalMedium(),
          controller.selectedBillUserType == BillUserType.Other.index
              ?
              // SizedBox.shrink()
              ShadowedTextField(
                  isError: controller.checkFieldHasError('notificationNumber'),
                  formControlName: 'notificationNumber',
                  maxLength: 11,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                  ],
                  onChange: (val) {
                    controller.recipientPhoneNumberController.value =
                        TextEditingValue(
                            text: val,
                            selection: TextSelection(
                                baseOffset: val.length,
                                extentOffset: val.length));
                    if (controller.formKey.currentState!
                        .fields['notificationNumber']!.hasError) {
                      controller
                          .formKey.currentState!.fields['notificationNumber']!
                          .reset();
                      controller.update();
                    }
                  },
                  validator: (value) {
                    if (value == null || value.trim() == "")
                      return "required".tr;
                    else if (!AppConstants.BD_PHONE_REGEX.hasMatch(value))
                      return "invalid_phone_message".tr;
                    else
                      return null;
                  },
                  ctrl: controller.recipientPhoneNumberController,
                  hintText: "notification_number".tr,
                )
              : SizedBox.shrink(),
        ],
      );

  Widget REBPostpaidFormFields(TrnsController controller, context) => Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpaceVerticalMedium(),
          ShadowedTextField(
            maxLength: 40,
            formKey: controller.formKey,
            keyboardType: TextInputType.number,
            formControlName: 'customerNumber',
            validator: (value) {
              if (value == null || value.trim() == "")
                return "required".tr;
              else if (value.length > 40)
                return "not_greater_than".trArgs(['40']);
              else
                return null;
            },
            ctrl: controller.customerNumberController,
            hintText: "sms_account_number".tr,
          ),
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
                                controller.updateSelectedBillUserType(value);
                              },
                            ))
                        .toList()),
          ),
          SpaceVerticalMedium(),
          controller.selectedBillUserType == BillUserType.Other.index
              ?
              // SizedBox.shrink()
              ShadowedTextField(
                  isError: controller.checkFieldHasError('notificationNumber'),
                  formControlName: 'notificationNumber',
                  maxLength: 11,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                  ],
                  onChange: (val) {
                    controller.recipientPhoneNumberController.value =
                        TextEditingValue(
                            text: val,
                            selection: TextSelection(
                                baseOffset: val.length,
                                extentOffset: val.length));
                    if (controller.formKey.currentState!
                        .fields['notificationNumber']!.hasError) {
                      controller
                          .formKey.currentState!.fields['notificationNumber']!
                          .reset();
                      controller.update();
                    }
                  },
                  validator: (value) {
                    if (value == null || value.trim() == "")
                      return "required".tr;
                    else if (!AppConstants.BD_PHONE_REGEX.hasMatch(value))
                      return "invalid_phone_message".tr;
                    else
                      return null;
                  },
                  ctrl: controller.recipientPhoneNumberController,
                  hintText: "notification_number".tr,
                )
              : SizedBox.shrink(),
        ],
      );

  Widget REBJamanatFormFields(TrnsController controller, context) => Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpaceVerticalMedium(),

          // Ref / Bill Number Field
          ShadowedTextField(
            maxLength: 40,
            formKey: controller.formKey,
            keyboardType: TextInputType.number,
            formControlName: 'billNumber',
            validator: (value) {
              if (value == null || value.trim() == "")
                return "required".tr;
              else if (value.length > 40)
                return "not_greater_than".trArgs(['40']);
              else
                return null;
            },
            ctrl: controller.customerNumberController,
            hintText: "ref".tr + "/" + "bill_number".tr,
          ),
          SpaceVerticalMedium(),

          // Tracking Number Field
          ShadowedTextField(
            maxLength: 40,
            formKey: controller.formKey,
            keyboardType: TextInputType.number,
            formControlName: 'trackingNumber',
            validator: (value) {
              if (value == null || value.trim() == "")
                return "required".tr;
              else if (value.length > 40)
                return "not_greater_than".trArgs(['40']);
              else
                return null;
            },
            ctrl: controller.customerNumberController,
            hintText: "tracking_number".tr,
          ),
          SpaceVerticalMedium(),

          // Mobile Number Field
          ShadowedTextField(
            maxLength: 40,
            formKey: controller.formKey,
            keyboardType: TextInputType.number,
            formControlName: 'mobileNumber',
            validator: (value) {
              if (value == null || value.trim() == "")
                return "required".tr;
              else if (value.length > 40)
                return "not_greater_than".trArgs(['40']);
              else
                return null;
            },
            ctrl: controller.customerNumberController,
            hintText: "mobile_number".tr,
          ),
          SpaceVerticalMedium(),

          // Name Field
          ShadowedTextField(
            maxLength: 40,
            formKey: controller.formKey,
            keyboardType: TextInputType.name,
            formControlName: 'name',
            validator: (value) {
              if (value == null || value.trim() == "")
                return "required".tr;
              else if (value.length > 40)
                return "not_greater_than".trArgs(['40']);
              else
                return null;
            },
            ctrl: controller.customerNumberController,
            hintText: "name".tr,
          ),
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
                                controller.updateSelectedBillUserType(value);
                              },
                            ))
                        .toList()),
          ),
          SpaceVerticalMedium(),
          controller.selectedBillUserType == BillUserType.Other.index
              ?
              // SizedBox.shrink()
              ShadowedTextField(
                  isError: controller.checkFieldHasError('notificationNumber'),
                  formControlName: 'notificationNumber',
                  maxLength: 11,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                  ],
                  onChange: (val) {
                    controller.recipientPhoneNumberController.value =
                        TextEditingValue(
                            text: val,
                            selection: TextSelection(
                                baseOffset: val.length,
                                extentOffset: val.length));
                    if (controller.formKey.currentState!
                        .fields['notificationNumber']!.hasError) {
                      controller
                          .formKey.currentState!.fields['notificationNumber']!
                          .reset();
                      controller.update();
                    }
                  },
                  validator: (value) {
                    if (value == null || value.trim() == "")
                      return "required".tr;
                    else if (!AppConstants.BD_PHONE_REGEX.hasMatch(value))
                      return "invalid_phone_message".tr;
                    else
                      return null;
                  },
                  ctrl: controller.recipientPhoneNumberController,
                  hintText: "notification_number".tr,
                )
              : SizedBox.shrink(),
        ],
      );

  Widget REBApplicationFeeFormFields(TrnsController controller, context) =>
      Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpaceVerticalMedium(),

          // Ref / Bill Number Field
          ShadowedTextField(
            maxLength: 40,
            formKey: controller.formKey,
            keyboardType: TextInputType.number,
            formControlName: 'billNumber',
            validator: (value) {
              if (value == null || value.trim() == "")
                return "required".tr;
              else if (value.length > 40)
                return "not_greater_than".trArgs(['40']);
              else
                return null;
            },
            ctrl: controller.customerNumberController,
            hintText: "ref".tr + "/" + "bill_number".tr,
          ),
          SpaceVerticalMedium(),

          // Mobile Number Field
          ShadowedTextField(
            maxLength: 40,
            formKey: controller.formKey,
            keyboardType: TextInputType.number,
            formControlName: 'mobileNumber',
            validator: (value) {
              if (value == null || value.trim() == "")
                return "required".tr;
              else if (value.length > 40)
                return "not_greater_than".trArgs(['40']);
              else
                return null;
            },
            ctrl: controller.customerNumberController,
            hintText: "mobile_number".tr,
          ),
          SpaceVerticalMedium(),

          // Name Field
          ShadowedTextField(
            maxLength: 40,
            formKey: controller.formKey,
            keyboardType: TextInputType.name,
            formControlName: 'name',
            validator: (value) {
              if (value == null || value.trim() == "")
                return "required".tr;
              else if (value.length > 40)
                return "not_greater_than".trArgs(['40']);
              else
                return null;
            },
            ctrl: controller.customerNumberController,
            hintText: "name".tr,
          ),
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
                                controller.updateSelectedBillUserType(value);
                              },
                            ))
                        .toList()),
          ),
          SpaceVerticalMedium(),
          controller.selectedBillUserType == BillUserType.Other.index
              ?
              // SizedBox.shrink()
              ShadowedTextField(
                  isError: controller.checkFieldHasError('notificationNumber'),
                  formControlName: 'notificationNumber',
                  maxLength: 11,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                  ],
                  onChange: (val) {
                    controller.recipientPhoneNumberController.value =
                        TextEditingValue(
                            text: val,
                            selection: TextSelection(
                                baseOffset: val.length,
                                extentOffset: val.length));
                    if (controller.formKey.currentState!
                        .fields['notificationNumber']!.hasError) {
                      controller
                          .formKey.currentState!.fields['notificationNumber']!
                          .reset();
                      controller.update();
                    }
                  },
                  validator: (value) {
                    if (value == null || value.trim() == "")
                      return "required".tr;
                    else if (!AppConstants.BD_PHONE_REGEX.hasMatch(value))
                      return "invalid_phone_message".tr;
                    else
                      return null;
                  },
                  ctrl: controller.recipientPhoneNumberController,
                  hintText: "notification_number".tr,
                )
              : SizedBox.shrink(),
        ],
      );

  Widget NESCOPrePaidFormFields(TrnsController controller, context) => Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpaceVerticalMedium(),
          ShadowedTextField(
            formKey: controller.formKey,
            keyboardType: TextInputType.text,
            formControlName: 'meterNumber',
            validator: (value) {
              if (value == null || value.trim() == "")
                return "required".tr;
              else
                return null;
            },
            ctrl: controller.customerNumberController,
            hintText: "customer_number".tr,
          ),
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
                                controller.updateSelectedBillUserType(value);
                              },
                            ))
                        .toList()),
          ),
          SpaceVerticalMedium(),
          controller.selectedBillUserType == BillUserType.Other.index
              ?
              // SizedBox.shrink()
              ShadowedTextField(
                  isError: controller.checkFieldHasError('notificationNumber'),
                  formControlName: 'notificationNumber',
                  maxLength: 11,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                  ],
                  onChange: (val) {
                    controller.recipientPhoneNumberController.value =
                        TextEditingValue(
                            text: val,
                            selection: TextSelection(
                                baseOffset: val.length,
                                extentOffset: val.length));
                    if (controller.formKey.currentState!
                        .fields['notificationNumber']!.hasError) {
                      controller
                          .formKey.currentState!.fields['notificationNumber']!
                          .reset();
                      controller.update();
                    }
                  },
                  validator: (value) {
                    if (value == null || value.trim() == "")
                      return "required".tr;
                    else if (!AppConstants.BD_PHONE_REGEX.hasMatch(value))
                      return "invalid_phone_message".tr;
                    else
                      return null;
                  },
                  ctrl: controller.recipientPhoneNumberController,
                  hintText: "notification_number".tr,
                )
              : SizedBox.shrink(),
        ],
      );

  Widget NESCOPostPaidFormFields(TrnsController controller, context) {
    List<int> years = [
      DateTime.now().year - 2,
      DateTime.now().year - 1,
      DateTime.now().year,
      DateTime.now().year + 1
    ];

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SpaceVerticalMedium(),
        ShadowedTextField(
          formKey: controller.formKey,
          keyboardType: TextInputType.text,
          formControlName: 'meterNumber',
          validator: (value) {
            if (value == null || value.trim() == "")
              return "required".tr;
            else
              return null;
          },
          ctrl: controller.customerNumberController,
          hintText: "consumer_number".tr,
        ),
        SpaceVerticalMedium(),
        ShadowedDropDownField(
          value: controller.selectedBillMonth == null
              ? null
              : controller.selectedBillMonth.toString(),
          validator: FormBuilderValidators.required(errorText: "required".tr),
          onChange: (val) {
            // controller.updateCorrectionType(int.parse(val));
            controller.selectedBillMonth = DateTimeUtil.months
                .indexOf(DateTimeUtil.months[int.parse(val)]);
            if (controller
                .formKey.currentState!.fields['billMonth']!.hasError) {
              controller.formKey.currentState!.fields['billMonth']!.reset();
              controller.formKey.currentState!.fields['billMonth']!
                  .didChange(val);
              controller.update();
            }
          },
          formControlName: 'billMonth',
          // value: regController.regOtherInfo.shopType,
          list: List<DropdownMenuItem<String>>.from(
              DateTimeUtil.months.map((item) => DropdownMenuItem<String>(
                    value: DateTimeUtil.months.indexOf(item).toString(),
                    child: Text(
                      item,
                      style: TextStyle(color: Colors.black),
                    ),
                  ))),
          hintText: 'bill_month'.tr,
          keyboardType: TextInputType.name,
        ),
        SpaceVerticalMedium(),
        ShadowedDropDownField(
          value: controller.selectedBillYear == null
              ? null
              : controller.selectedBillYear.toString(),
          validator: FormBuilderValidators.required(errorText: "required".tr),
          onChange: (val) {
            controller.selectedBillYear = int.parse(val);
            if (controller
                .formKey.currentState!.fields['selectedBillYear']!.hasError) {
              controller.formKey.currentState!.fields['selectedBillYear']!
                  .reset();
              controller.formKey.currentState!.fields['selectedBillYear']!
                  .didChange(val);
              controller.update();
            }
          },
          formControlName: 'selectedBillYear',
          // value: regController.regOtherInfo.shopType,
          list: List<DropdownMenuItem<String>>.from(
              years.map((item) => DropdownMenuItem<String>(
                    value: item.toString(),
                    child: Text(
                      item.toString(),
                      style: TextStyle(color: Colors.black),
                    ),
                  ))),
          hintText: 'bill_year'.tr,
          keyboardType: TextInputType.name,
        ),
        SpaceVerticalMedium(),
        LayoutBuilder(
          builder: (BuildContext lcontext, BoxConstraints lconstraints) => Row(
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
                          controller.updateSelectedBillUserType(value);
                        },
                      ))
                  .toList()),
        ),
        SpaceVerticalMedium(),
        controller.selectedBillUserType == BillUserType.Other.index
            ?
            // SizedBox.shrink()
            ShadowedTextField(
                isError: controller.checkFieldHasError('notificationNumber'),
                formControlName: 'notificationNumber',
                maxLength: 11,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                ],
                onChange: (val) {
                  controller.recipientPhoneNumberController.value =
                      TextEditingValue(
                          text: val,
                          selection: TextSelection(
                              baseOffset: val.length,
                              extentOffset: val.length));
                  if (controller.formKey.currentState!
                      .fields['notificationNumber']!.hasError) {
                    controller
                        .formKey.currentState!.fields['notificationNumber']!
                        .reset();
                    controller.update();
                  }
                },
                validator: (value) {
                  if (value == null || value.trim() == "")
                    return "required".tr;
                  else if (!AppConstants.BD_PHONE_REGEX.hasMatch(value))
                    return "invalid_phone_message".tr;
                  else
                    return null;
                },
                ctrl: controller.recipientPhoneNumberController,
                hintText: "notification_number".tr,
              )
            : SizedBox.shrink(),
      ],
    );
  }

  Widget merchantPaymentFormFields(TrnsController controller, context) =>
      Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpaceVerticalMedium(),
          ShadowedTextField(
            maxLength: 11,
            suffixIconPath: ImageConstants.PERSON,
            formControlName: 'notificationNumber',
            ctrl: controller.recipientPhoneNumberController,
            hintText: "b2b_collection_mobile_number".tr,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
              // FilteringTextInputFormatter.allow(
              //     RegExp(r'(^(\+8801|8801|01|008801))[1|3-9]{1}(\d){8}')),
            ],
            onChange: (val) {
              controller.recipientPhoneNumberController.value =
                  TextEditingValue(
                      text: val,
                      selection: TextSelection(
                          baseOffset: val.length, extentOffset: val.length));
              if (controller.formKey.currentState!.fields['notificationNumber']!
                  .hasError) {
                controller.formKey.currentState!.fields['notificationNumber']!
                    .reset();
                controller.update();
              }
            },
            validator: (value) {
              if (value == null || value.trim() == "") {
                return "required".tr;
              } else if (!AppConstants.BD_PHONE_REGEX.hasMatch(value)) {
                return "invalid_phone_message".tr;
              } else
                return null;
            },
          ),
          SpaceVerticalExtraLarge(),
          Center(
            child: Text(
              "or".tr,
              style: TextStyle(color: SubTextColor),
              textAlign: TextAlign.center,
            ),
          ),
          SpaceVerticalExtraLarge(),
          Container(
            alignment: Alignment(0, 0),
            height: 163,
            child: GestureDetector(
                onTap: () async {
                  await onMerchantQRCodeTap(controller);
                },
                child: SvgPicture.asset(
                  ImageConstants.scan_qr,
                  fit: BoxFit.scaleDown,
                )),
          ),
          SpaceVerticalMedium(),
          Center(
            child: Text(
              "scan_b2b_collection_qr_code".tr,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      );

  /// Ek Pay Form Fields
  Widget EkPayFormFields(TrnsController controller, context) => Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpaceVerticalMedium(),

          /// Meter Number Text Field
          if (int.parse(Get.parameters['trnsType']!) == TrnsType.WZPDCE.index ||
              int.parse(Get.parameters['trnsType']!) == TrnsType.BAKHRE.index ||
              int.parse(Get.parameters['trnsType']!) == TrnsType.JALGE.index ||
              int.parse(Get.parameters['trnsType']!) == TrnsType.KGDCL.index ||
              int.parse(Get.parameters['trnsType']!) ==
                  TrnsType.PASGE.index) ...[
            ShadowedTextField(
              formKey: controller.formKey,
              keyboardType: TextInputType.text,
              formControlName: 'meterNumber',
              ctrl: controller.customerNumberController,
              hintText: "account_number".tr,
              onChange: (val) {
                controller.customerNumberController.value = TextEditingValue(
                    text: val,
                    selection: TextSelection(
                        baseOffset: val.length, extentOffset: val.length));
                if (controller
                    .formKey.currentState!.fields['meterNumber']!.hasError) {
                  controller.formKey.currentState!.fields['meterNumber']!
                      .reset();
                  controller.update();
                }
              },
              validator: (value) {
                if (value == null || value.trim() == "")
                  return "required".tr;
                else
                  return null;
              },
            ),
          ]
          // Land Tax Token Number input field
          else if (int.parse(Get.parameters['trnsType']!) ==
              TrnsType.LNTXE.index) ...[
            ShadowedTextField(
              formKey: controller.formKey,
              keyboardType: TextInputType.text,
              formControlName: 'meterNumber',
              ctrl: controller.customerNumberController,
              hintText: "token_number".tr,
              onChange: (val) {
                controller.customerNumberController.value = TextEditingValue(
                    text: val,
                    selection: TextSelection(
                        baseOffset: val.length, extentOffset: val.length));
                if (controller
                    .formKey.currentState!.fields['meterNumber']!.hasError) {
                  controller.formKey.currentState!.fields['meterNumber']!
                      .reset();
                  controller.update();
                }
              },
              validator: (value) {
                if (value == null || value.trim() == "")
                  return "required".tr;
                else
                  return null;
              },
            ),
          ]
          // Bill Number input field
          else ...[
            ShadowedTextField(
              formKey: controller.formKey,
              keyboardType: TextInputType.text,
              formControlName: 'meterNumber',
              ctrl: controller.customerNumberController,
              hintText: "bill_number".tr,
              onChange: (val) {
                controller.customerNumberController.value = TextEditingValue(
                    text: val,
                    selection: TextSelection(
                        baseOffset: val.length, extentOffset: val.length));
                if (controller
                    .formKey.currentState!.fields['meterNumber']!.hasError) {
                  controller.formKey.currentState!.fields['meterNumber']!
                      .reset();
                  controller.update();
                }
              },
              validator: (value) {
                if (value == null || value.trim() == "")
                  return "required".tr;
                else
                  return null;
              },
            ),
          ],

          SpaceVerticalMedium(),

          /// If TrnsType is
          ///
          /// Bakhrabad Gas (BAKHRE) /
          /// Jalalabad Gas (JALGE) /
          /// Pacschimanchal Gas (PASGE) /
          /// Karnaphuli Gas (KGDCL)
          ///
          /// then show Mobile Number text field
          if ((int.parse(Get.parameters['trnsType']!) ==
                  TrnsType.BAKHRE.index) ||
              (int.parse(Get.parameters['trnsType']!) ==
                  TrnsType.JALGE.index) ||
              (int.parse(Get.parameters['trnsType']!) ==
                  TrnsType.KGDCL.index) ||
              (int.parse(Get.parameters['trnsType']!) ==
                  TrnsType.PASGE.index)) ...[
            ShadowedTextField(
              formControlName: 'mobileNumberInput',
              maxLength: 11,
              ctrl: controller.ekPayMobileNumberController,
              hintText: 'mobile_number'.tr,
              keyboardType: TextInputType.number,
              isError: controller.checkFieldHasError('mobileNumberInput'),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
              ],
              onChange: (value) {
                controller.ekPayMobileNumberController.value = TextEditingValue(
                    text: value,
                    selection: TextSelection(
                        baseOffset: value.length, extentOffset: value.length));
                if (controller.formKey.currentState!
                    .fields['mobileNumberInput']!.hasError) {
                  controller.formKey.currentState!.fields['mobileNumberInput']!
                      .reset();
                  controller.update();
                }
              },
              validator: (value) {
                if (value == null || value.trim() == "")
                  return "required".tr;
                else if (!AppConstants.BD_PHONE_REGEX.hasMatch(value))
                  return "invalid_phone_message".tr;
                else
                  return null;
              },
            ),
            SpaceVerticalMedium(),
          ] else
            SizedBox.shrink(),

          /// If TrnsType is
          ///
          /// West Zone Post Paid (WZPDCE) /
          /// Bakhrabad Gas (BAKHRE)
          ///
          /// then show Bill Type field
          if (int.parse(Get.parameters['trnsType']!) == TrnsType.WASAKE.index ||
              int.parse(Get.parameters['trnsType']!) ==
                  TrnsType.BAKHRE.index) ...[
            ShadowedDropDownField(
              isError: controller.checkFieldHasError('billTypeSelector'),
              validator:
                  FormBuilderValidators.required(errorText: "required".tr),
              onChange: (value) {
                controller.selectedEkPayBillType = value;
                if (controller.formKey.currentState!.fields['billTypeSelector']!
                    .hasError) {
                  controller.formKey.currentState!.fields['billTypeSelector']!
                      .reset();
                  controller.formKey.currentState!.fields['billTypeSelector']!
                      .didChange(value);
                  controller.update();
                }
              },
              list: controller.getEkPayBillTypes(),
              formControlName: 'billTypeSelector',
              hintText: 'bill_type'.tr,
              keyboardType: TextInputType.name,
            ),
            // SpaceVerticalMedium(),
          ] else
            SizedBox.shrink(),

          /// If TrnsType is
          ///
          /// Khulna WASA (WASAKE) /
          /// Bakhrabad Gas (BAKHRE)
          ///
          /// then create a medium space Bill Type / Meter Type Field
          if (int.parse(Get.parameters['trnsType']!) == TrnsType.WASAKE.index ||
              int.parse(Get.parameters['trnsType']!) == TrnsType.BAKHRE.index)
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
                                controller.updateSelectedBillUserType(value);
                              },
                            ))
                        .toList()),
          ),
          SpaceVerticalMedium(),
          controller.selectedBillUserType == BillUserType.Other.index
              ?

              /// Notification Type Field
              ShadowedTextField(
                  formControlName: 'notificationNumber',
                  maxLength: 11,
                  ctrl: controller.recipientPhoneNumberController,
                  hintText: "notification_number".tr,
                  keyboardType: TextInputType.number,
                  isError: controller.checkFieldHasError('notificationNumber'),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                  ],
                  onChange: (val) {
                    controller.recipientPhoneNumberController.value =
                        TextEditingValue(
                            text: val,
                            selection: TextSelection(
                                baseOffset: val.length,
                                extentOffset: val.length));
                    if (controller.formKey.currentState!
                        .fields['notificationNumber']!.hasError) {
                      controller
                          .formKey.currentState!.fields['notificationNumber']!
                          .reset();
                      controller.update();
                    }
                  },
                  validator: (value) {
                    if (value == null || value.trim() == "")
                      return "required".tr;
                    else if (!AppConstants.BD_PHONE_REGEX.hasMatch(value))
                      return "invalid_phone_message".tr;
                    else
                      return null;
                  },
                )
              : SizedBox.shrink(),
        ],
      );

// BPDBPR Form Fields
  Widget BPDBPRFormFields(TrnsController controller, context) => Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpaceVerticalMedium(),

          /// Meter Number Text Field
          ShadowedTextField(
            maxLength: 40,
            formKey: controller.formKey,
            keyboardType: TextInputType.number,
            formControlName: 'meterNumber',
            ctrl: controller.customerNumberController,
            hintText: "meter_number".tr,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9]'))
            ],
            onChange: (val) {
              controller.customerNumberController.value = TextEditingValue(
                  text: val,
                  selection: TextSelection(
                      baseOffset: val.length, extentOffset: val.length));
              if (controller
                  .formKey.currentState!.fields['meterNumber']!.hasError) {
                controller.formKey.currentState!.fields['meterNumber']!.reset();
                controller.update();
              }
            },
            validator: (value) {
              if (value == null || value.trim() == "")
                return "required".tr;
              else if (value.length > 40)
                return "not_greater_than".trArgs(['40']);
              else
                return null;
            },
          ),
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
                                controller.updateSelectedBillUserType(value);
                              },
                            ))
                        .toList()),
          ),
          SpaceVerticalMedium(),
          controller.selectedBillUserType == BillUserType.Other.index
              ?

              /// Notification Type Field
              ShadowedTextField(
                  formControlName: 'notificationNumber',
                  maxLength: 11,
                  ctrl: controller.recipientPhoneNumberController,
                  hintText: "notification_number".tr,
                  keyboardType: TextInputType.number,
                  isError: controller.checkFieldHasError('notificationNumber'),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                  ],
                  onChange: (val) {
                    controller.recipientPhoneNumberController.value =
                        TextEditingValue(
                            text: val,
                            selection: TextSelection(
                                baseOffset: val.length,
                                extentOffset: val.length));
                    if (controller.formKey.currentState!
                        .fields['notificationNumber']!.hasError) {
                      controller
                          .formKey.currentState!.fields['notificationNumber']!
                          .reset();
                      controller.update();
                    }
                  },
                  validator: (value) {
                    if (value == null || value.trim() == "")
                      return "required".tr;
                    else if (!AppConstants.BD_PHONE_REGEX.hasMatch(value))
                      return "invalid_phone_message".tr;
                    else
                      return null;
                  },
                )
              : SizedBox.shrink(),
        ],
      );

  Widget getFormFields(controller, context) {
    print("Context: $context");
    if ((int.parse(Get.parameters['trnsType']!) == TrnsType.NIDFees.index)) {
      return nidFormFields(controller, context);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.CashIn.index)) {
      return cashInFormFields(controller, context);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.Institution.index)) {
      return institutionFormFields(controller, context);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.Insurance.index)) {
      return insuranceFormFields(controller, context);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.DPDCPostPaid.index)) {
      return DPDCPostPaidFormFields(controller, context);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.DPDCPrePaid.index)) {
      return DPDCPrePaidFormFields(controller, context);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.DESCOPrePaid.index)) {
      return DESCOPrePaidFormFields(controller, context);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.DESCOPostPaid.index)) {
      return DESCOPostPaidFormFields(controller, context);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.NESCOPrepaid.index)) {
      return NESCOPrePaidFormFields(controller, context);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.NESCOPostpaid.index)) {
      return NESCOPostPaidFormFields(controller, context);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.REBPrepaid.index)) {
      return REBPrepaidFormFields(controller, context);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.REBPostpaid.index)) {
      return REBPostpaidFormFields(controller, context);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.REBJ.index)) {
      return REBJamanatFormFields(controller, context);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.REBF.index)) {
      return REBApplicationFeeFormFields(controller, context);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.MerchantPayment.index)) {
      return merchantPaymentFormFields(controller, context);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
            TrnsType.WASADE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.WASAKE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.BAKHRE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.WZPDCE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.JALGE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.KGDCL.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.PASGE.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.LNTXE.index)) {
      return EkPayFormFields(controller, context);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.BPDBPR.index)) {
      return BPDBPRFormFields(controller, context);
    } else
      return SizedBox.shrink();
  }

  void onNextTap() {
    TrnsController controller = Get.find<TrnsController>();
    controller.gotoNextScreen();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
        child: GetBuilder<TrnsController>(initState: (_) {
      TrnsController controller = Get.find<TrnsController>();
      controller.resetValues();
      controller.isLoading = false;
      if (int.parse(Get.parameters['trnsType']!) == TrnsType.NIDFees.index) {
        controller.isLoading = true;
        controller.fetchNidServices();
      } else if (int.parse(Get.parameters['trnsType']!) ==
          TrnsType.WASADE.index) {
        controller.selectedEkPayBillerType = "WASADE";
        // controller.customerNumberController.text = "210400315920";
      } else if (int.parse(Get.parameters['trnsType']!) ==
          TrnsType.WASAKE.index) {
        controller.selectedEkPayBillerType = "WASAKE";
        // controller.customerNumberController.text = "2987140";
      } else if (int.parse(Get.parameters['trnsType']!) ==
          TrnsType.BAKHRE.index) {
        controller.selectedEkPayBillerType = "BAKHRE";
        // controller.customerNumberController.text = "1010NM-101070";
      } else if (int.parse(Get.parameters['trnsType']!) ==
          TrnsType.WZPDCE.index) {
        controller.selectedEkPayBillerType = "WZPDCE";
        // controller.customerNumberController.text = "303222065";
      } else if (int.parse(Get.parameters['trnsType']!) ==
          TrnsType.JALGE.index) {
        controller.selectedEkPayBillerType = "JALGE";
      } else if (int.parse(Get.parameters['trnsType']!) ==
          TrnsType.PASGE.index) {
        controller.selectedEkPayBillerType = "PASGE";
      } else if (int.parse(Get.parameters['trnsType']!) ==
          TrnsType.LNTXE.index) {
        controller.selectedEkPayBillerType = "LNTXE";
      } else if (int.parse(Get.parameters['trnsType']!) ==
          TrnsType.KGDCL.index) {
        controller.selectedEkPayBillerType = "KGDCL";
      } else if (int.parse(Get.parameters['trnsType']!) ==
          TrnsType.BPDBPR.index) {
        controller.selectedEkPayBillerType = "BPDBPR";
      } else if (int.parse(Get.parameters['trnsType']!) ==
          TrnsType.DPDCPrePaid.index) {
        controller.selectedEkPayBillerType = "DPDCPR";
      }
    }, builder: (controller) {
      return Scaffold(
        appBar: CustomAppBar(
          title: getTrnsAppBarTitle(
              transactionType: int.parse(Get.parameters['trnsType']!),
              overWriteTitle: controller.companyAppBarTitle()),
        ),
        body: controller.isLoading
            ? Container(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            : SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.only(
                      left: AppLeftPadding, right: AppRightPadding, top: 30),
                  child: FormBuilder(
                    autovalidateMode: AutovalidateMode.disabled,
                    key: controller.formKey,
                    child: Column(
                      children: [
                        getHeaderInfo(controller),
                        SpaceVerticalSmall(),
                        getFormFields(controller, context),
                      ],
                    ),
                  ),
                ),
              ),
        bottomNavigationBar: BottomWidget(
          children: [
            Padding(
              padding: EdgeInsets.only(
                  bottom: SizeConfig.screenHeight! * FooterTextPadding),
              child: controller.isNextLoading
                  ? Container(
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    )
                  : FooterButton(
                      title: 'next'.tr,
                      onPress: controller.isLoading ? null : () => onNextTap()),
            ),
          ],
        ),
      );
    }));
  }
}

import 'package:agentapp/controller/trns_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/configDataModel.dart';
import 'package:agentapp/models/dpdc_fetch_model.dart';
import 'package:agentapp/models/fees_and_charges_model.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/amount_tag.dart';
import 'package:agentapp/view/commonComponents/bottom_widget.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:agentapp/view/commonComponents/header_underlined.dart';
import 'package:agentapp/view/commonComponents/shadowed_radio_button.dart';
import 'package:agentapp/view/commonComponents/shadowed_text_field.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../../helper/app_utlis.dart';

class TrnsAmountInputScreen extends StatefulWidget {
  @override
  _TrnsAmountInputScreenState createState() => _TrnsAmountInputScreenState();
}

class _TrnsAmountInputScreenState extends State<TrnsAmountInputScreen> {
  GlobalKey<FormBuilderState> formKey = GlobalKey<FormBuilderState>();
  var amountFocusNode = FocusNode();
  TextEditingController dsrPhoneNumberController = TextEditingController(
    text: "",
  );
  TextEditingController destributorPhoneNumberController =
      TextEditingController(text: "");
  bool isDsrSelected = true;
  FeesAndChargesModel feesAndCharges = FeesAndChargesModel();
  Widget nidHeaderInfo() => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Text(
        "nid_fees".tr,
        style: TextStyle(
          fontSize: Dimensions.FONT_SIZE_DEFAULT,
          color: SubTextColor,
        ),
      ),
      SvgPicture.asset(
        ImageConstants.nidSvg,
        height: 23,
        fit: BoxFit.fitHeight,
        color: PrimaryColor,
      ),
    ],
  );

  Widget cashInHeaderInfo(String recipientNumber) => Row(
    mainAxisAlignment: MainAxisAlignment.start,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Text(
        "To:",
        style: TextStyle(
          fontSize: Dimensions.FONT_SIZE_DEFAULT,
          color: SubTextColor,
        ),
      ),
      SpaceHorizontalSmall(),
      Text(
        recipientNumber,
        style: TextStyle(
          fontSize: Dimensions.FONT_SIZE_DEFAULT,
          color: SubTextColor,
        ),
      ),
    ],
  );
  Widget b2bRefundHeaderInfo(String recipientNumber) =>
      dsrPhoneNumberController.text != '' &&
          destributorPhoneNumberController.text != ''
      ? LayoutBuilder(
          builder: (BuildContext lcontext, BoxConstraints lconstraints) => Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: BillUserType.values
                .map(
                  (e) => Column(
                    children: [
                      ShadowedRadioButton(
                        text:
                            // '${e.index == 0 ? 'DSO' : 'Distributor'} (${recipientNumber})',
                            '${e.index == 0 ? 'DSO (${dsrPhoneNumberController.text})' : 'Distributor (${destributorPhoneNumberController.text})'}',
                        value: e.index == 0 ? true : false,
                        groupValue: isDsrSelected,
                        onChange: (value) {
                          print(value);
                          isDsrSelected = value;
                          TrnsController controller =
                              Get.find<TrnsController>();
                          controller.isRefundDSR = value;
                          controller.update();
                        },
                      ),
                      e.index == 0 ? SpaceVerticalSmall() : SizedBox.shrink(),
                    ],
                  ),
                )
                .toList(),
          ),
        )
      : Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "To:",
              style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                color: SubTextColor,
              ),
            ),
            SpaceHorizontalSmall(),
            Text(
              recipientNumber != ''
                  ? '${isDsrSelected ? 'DSO' : 'Distributor'} (${recipientNumber})'
                  : 'Not Found',
              style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                color: SubTextColor,
              ),
            ),
          ],
        );
  Widget insuranceHeaderInfo(TrnsController controller) => Row(
    mainAxisAlignment: MainAxisAlignment.start,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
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
        child: CachedNetworkImage(
          imageUrl: controller.selectedCompany!.iconSource!,
          height: 40,
          width: 40,
          fit: BoxFit.contain,
          placeholder: (context, url) => CircularProgressIndicator(),
          errorWidget: (context, url, error) =>
              Image.asset(ImageConstants.TAP_LOGO, fit: BoxFit.contain),
        ),
        // Image.network(controller.selectedCompany!.iconSource!,
        //     height: 40, width: 40, fit: BoxFit.contain),
      ),
    ],
  );

  Widget merchantPaymentHeaderInfo(TrnsController controller) => Row(
    mainAxisAlignment: MainAxisAlignment.start,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Text(
        "To:",
        style: TextStyle(
          fontSize: Dimensions.FONT_SIZE_DEFAULT,
          color: SubTextColor,
        ),
      ),
      SpaceHorizontalSmall(),
      Text(
        controller.merchantNameController.text,
        style: TextStyle(
          fontSize: Dimensions.FONT_SIZE_DEFAULT,
          color: SubTextColor,
        ),
      ),
    ],
  );

  Widget baseHeaderInfo(TrnsController controller, String label) => Row(
    mainAxisAlignment: MainAxisAlignment.start,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Text(
        "To:",
        style: TextStyle(
          fontSize: Dimensions.FONT_SIZE_DEFAULT,
          color: SubTextColor,
        ),
      ),
      SpaceHorizontalSmall(),
      Text(
        label,
        style: TextStyle(
          fontSize: Dimensions.FONT_SIZE_DEFAULT,
          color: SubTextColor,
        ),
      ),
    ],
  );

  Widget getHeaderInfo({payload, TrnsController? controller}) {
    if ((int.parse(Get.parameters['trnsType']!) == TrnsType.NIDFees.index)) {
      return nidHeaderInfo();
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.CashIn.index)) {
      return cashInHeaderInfo(payload['recipientNumber']);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.Insurance.index)) {
      return insuranceHeaderInfo(controller!);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.DESCOPrePaid.index)) {
      return insuranceHeaderInfo(controller!);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.B2BREFUND.index)) {
      // controller.recipientPhoneNumberController.text = '017111111111';
      return b2bRefundHeaderInfo(
        isDsrSelected
            ? dsrPhoneNumberController.text
            : destributorPhoneNumberController.text,
      );
    } else if ((int.parse(Get.parameters['trnsType']!) ==
            TrnsType.REBPrepaid.index) ||
        (int.parse(Get.parameters['trnsType']!) ==
            TrnsType.DPDCPrePaid.index) ||
        (int.parse(Get.parameters['trnsType']!) == TrnsType.BPDBPR.index)) {
      return insuranceHeaderInfo(controller!);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.MerchantPayment.index)) {
      return merchantPaymentHeaderInfo(controller!);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.NESCOPrepaid.index)) {
      return insuranceHeaderInfo(controller!);
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.Institution.index)) {
      return insuranceHeaderInfo(controller!);
    } else
      return SizedBox.shrink();
  }

  void checkInputRange(String code) {
    TrnsController controller = Get.find<TrnsController>();
    // List<ConfigDataModel> configDataList = [];
    controller.isNextLoading = true;
    controller.update();
    controller
        .fetchConfigData()
        .then((Response response) {
          controller.isNextLoading = false;
          controller.update();
          if (response.statusCode == 200) {
            ConfigDataModel configDataModel = ConfigDataModel.fromJson(
              response.body,
            );

            FeaturesConfigList? feature = configDataModel.featuresConfigList
                .firstWhereOrNull((f) => f.code == code);

            bool exceedMaxAmount = false;
            bool exceedMinAmount = false;

            if (feature!.maxAmount != -1 &&
                double.parse(controller.amountTextController.text) >
                    feature.maxAmount!) {
              exceedMaxAmount = true;
            }
            if (feature.minAmount != -1 &&
                double.parse(controller.amountTextController.text) <
                    feature.minAmount!) {
              exceedMinAmount = true;
            }

            if (exceedMinAmount || exceedMaxAmount) {
              String errorText =
                  'Amount can not be less than ৳${feature.minAmount}';
              if (exceedMaxAmount) {
                errorText = 'Amount can not be more than ৳${feature.maxAmount}';
              }
              showMessageDialog(
                isError: true,
                bodyContent: Text(errorText, textAlign: TextAlign.center),
                footerContent: Text(
                  'try_again'.tr,
                  style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_LARGE,
                    color: BtnTextColor,
                  ),
                ),
                footerBgColor: ErrorColor,
                footerWidgetOnTap: () => Get.back(),
              );
            } else {
              if (int.parse(Get.parameters['trnsType']!) ==
                  TrnsType.CashIn.index) {
                sufficientBalanceCheck(code);
              } else if (int.parse(Get.parameters['trnsType']!) ==
                  TrnsType.B2BREFUND.index) {
                sufficientBalanceCheck(code);
              } else if (int.parse(Get.parameters['trnsType']!) ==
                  TrnsType.Insurance.index) {
                sufficientBalanceCheck(controller.selectedCompany!.code!);
              } else if (int.parse(Get.parameters['trnsType']!) ==
                  TrnsType.MerchantPayment.index) {
                sufficientBalanceCheck(code);
              } else {
                Get.toNamed(
                  RouteHelper.getTrnsSubmitScreen(
                    int.parse(Get.parameters['trnsType']!),
                  ),
                );
              }
            }
          }
        })
        .catchError((value) {
          controller.isNextLoading = false;
          controller.update();
        });
  }

  void sufficientBalanceCheck(String code) {
    TrnsController controller = Get.find<TrnsController>();
    controller.isNextLoading = true;
    controller.update();
    controller
        .fetchFeesAndCharges(code)
        .then((response) {
          controller.isNextLoading = false;
          controller.update();
          if (response.statusCode == 200) {
            feesAndCharges = FeesAndChargesModel.fromJson(response.body);
            if (feesAndCharges.HasSufficientBalance!) {
              if ((int.parse(Get.parameters['trnsType']!) ==
                  TrnsType.MerchantPayment.index)) {
                merchantPurposePopup();
              } else {
                Get.toNamed(
                  RouteHelper.getTrnsSubmitScreen(
                    int.parse(Get.parameters['trnsType']!),
                  ),
                );
              }
            } else {
              showSnackBar(
                message: "insufficient_funds".tr,
                type: SnackbarType.Failed.index,
              );
            }
          } else {
            showSnackBar(
              message: 'Something went wrong. Try later.',
              type: SnackbarType.Failed.index,
            );
          }
        })
        .catchError((error) {
          controller.isNextLoading = false;
          controller.update();
          showSnackBar(
            message: 'Something went wrong. Try later.',
            type: SnackbarType.Failed.index,
          );
          print(error);
        });
  }

  void DPDCPrepaidFetch() async {
    TrnsController controller = Get.find<TrnsController>();
    controller.isNextLoading = true;
    controller.update();

    var actions = [
      controller.DPDCPrePaidFetch(),
      controller.fetchCurrentBalance(),
    ];

    List<Response> responses = await Future.wait(actions);

    if (responses.any((element) => element.statusCode != 200)) {
      String? message = "";

      if (responses[0].body['message'] != null ||
          responses[0].body['message'] != "")
        message = responses[0].body['message'];
      else if (responses[1].body['message'] != null ||
          responses[0].body['message'] != "")
        message = responses[1].body['message'];
      else
        message = 'Something went wrong. Try later.';

      showSnackBar(message: message, type: SnackbarType.Failed.index);
    } else {
      controller.setBalanceFromResponse(responses[1]);

      controller.dpdcFetchModal = DPDCFetchModal.fromJson(responses[0].body);

      if (double.parse(controller.amountTextController.text) >
          controller.walletBalance) {
        showSnackBar(
          message: "insufficient_funds".tr,
          type: SnackbarType.Failed.index,
        );
      } else {
        Get.toNamed(
          RouteHelper.getTrnsInfoConfirmationScreen(
            int.parse(Get.parameters['trnsType']!),
          ),
        );
      }
    }

    controller.isNextLoading = false;
    controller.update();
  }

  void checkAmountThreshold(TrnsController controller) {
    controller.isNextLoading = true;
    controller.update();
    var action = controller.fetchDescoPrepaidBreakdown;
    if (int.parse(Get.parameters['trnsType']!) == TrnsType.NESCOPrepaid.index) {
      action = controller.fetchNescoPrepaidBreakdown;
    }
    action()
        .then((response) {
          controller.isNextLoading = false;
          controller.update();
          if (response.statusCode == 200) {
            Get.toNamed(
              RouteHelper.getTrnsInfoConfirmationScreen(
                int.parse(Get.parameters['trnsType']!),
              ),
            );
          } else {
            showMessageDialog(
              isError: true,
              isDismissible: true,
              onClose: () {},
              bodyContent: Text(
                response.body['message'],
                textAlign: TextAlign.center,
              ),
              footerContent: Text(
                'back'.tr,
                style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_LARGE,
                  color: BtnTextColor,
                ),
              ),
              footerBgColor: ErrorColor,
              footerWidgetOnTap: () => Get.back(),
            );
          }
        })
        .catchError((err) {
          controller.isNextLoading = false;
          controller.update();
          showMessageDialog(
            isError: true,
            isDismissible: true,
            bodyContent: Text(
              'something_went_wrong'.tr,
              textAlign: TextAlign.center,
            ),
            footerContent: Text(
              'back'.tr,
              style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_LARGE,
                color: BtnTextColor,
              ),
            ),
            footerBgColor: ErrorColor,
            footerWidgetOnTap: () => Get.back(),
          );
        });
  }

  void gotoNextScreen(TrnsController controller) {
    // controller.checkBalanceAndFetchCharges(setLoading: false);
    controller.errorMessage = '';
    controller.pinValid = false;
    if (int.parse(Get.parameters['trnsType']!) == TrnsType.DESCOPrePaid.index) {
      checkAmountThreshold(controller);
    } else if (int.parse(Get.parameters['trnsType']!) ==
        TrnsType.NESCOPrepaid.index) {
      checkAmountThreshold(controller);
    } else if (int.parse(Get.parameters['trnsType']!) ==
        TrnsType.B2BREFUND.index) {
      if (isDsrSelected)
        controller.recipientPhoneNumberController.text =
            dsrPhoneNumberController.text;
      else
        controller.recipientPhoneNumberController.text =
            destributorPhoneNumberController.text;
      checkInputRange('PAY');
    } else if (int.parse(Get.parameters['trnsType']!) ==
        TrnsType.CashIn.index) {
      checkInputRange('DP');
    } else if (int.parse(Get.parameters['trnsType']!) ==
        TrnsType.Insurance.index) {
      checkInputRange('INS');
    } else if (int.parse(Get.parameters['trnsType']!) ==
        TrnsType.REBPrepaid.index) {
      sufficientBalanceCheck('REBPR');
    } else if (int.parse(Get.parameters['trnsType']!) ==
        TrnsType.BPDBPR.index) {
      controller.getFeesAndCommissionForBPDB('BPDBPR', '8801622873320');
    } else if (int.parse(Get.parameters['trnsType']!) ==
        TrnsType.DPDCPrePaid.index) {
      DPDCPrepaidFetch();
    } else if (int.parse(Get.parameters['trnsType']!) ==
        TrnsType.MerchantPayment.index) {
      checkInputRange('MPAY');
    } else if (int.parse(Get.parameters['trnsType']!) ==
        TrnsType.Institution.index) {
      controller.fetchInstitutionFeesForAmountInput(
        code: controller.selectedCompany!.code!,
      );
    } else {
      Get.toNamed(
        RouteHelper.getTrnsSubmitScreen(int.parse(Get.parameters['trnsType']!)),
      );
    }
  }

  void merchantPurposePopup() {
    Get.find<TrnsController>().merchantPurposeInputController.text = "1";
    Get.bottomSheet(
      Container(
        margin: const EdgeInsets.symmetric(vertical: 20.0),
        padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
        height: 240.0,
        child: Column(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                HeaderUnderlined(
                  title: "Counter/Purpose",
                  textColor: COLOR_INPUT_TEXT,
                ),
              ],
            ),
            SpaceVerticalLarge(),
            FormBuilder(
              key: formKey,
              child: ShadowedTextField(
                formControlName: 'merchantPurpose',
                hintText: "Ex: 1",
                ctrl: Get.find<TrnsController>().merchantPurposeInputController,
                keyboardType: TextInputType.text,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9a-zA-Z.]')),
                ],
                validator: (value) {
                  if (value.trim() == '') {
                    return "required".tr;
                  }
                },
              ),
            ),
            SpaceVerticalMedium(),
            MaterialButton(
              height: SizeConfig.screenHeight! * BtnHeight,
              minWidth: double.infinity,
              splashColor: PrimaryColor,
              disabledColor: BtnDisableColor,
              disabledTextColor: BtnTextColor,
              color: PrimaryColor,
              textColor: BtnTextColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadiusMedium),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    'next'.tr,
                    style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_LARGE,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                    ),
                  ),
                  Icon(Icons.arrow_forward, color: Colors.white),
                ],
              ),
              onPressed: () {
                if (formKey.currentState != null &&
                    formKey.currentState!.validate()) {
                  Navigator.pop(context);
                  Get.toNamed(
                    RouteHelper.getTrnsSubmitScreen(
                      int.parse(Get.parameters['trnsType']!),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
      backgroundColor: Colors.white,
      isDismissible: true,
      shape: RoundedRectangleBorder(
        side: BorderSide.none,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
          bottomLeft: Radius.zero,
          bottomRight: Radius.zero,
        ),
      ),
      enableDrag: false,
    );
  }

  void shiftCursorToLeft(TextEditingController textController) {
    textController.selection = TextSelection.fromPosition(
      TextPosition(offset: textController.text.length),
    );
  }

  List<int> getAmounts() {
    if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.DESCOPrePaid.index)) {
      return [200, 500, 1000, 2000];
    } else if ((int.parse(Get.parameters['trnsType']!) ==
        TrnsType.B2BREFUND.index)) {
      return [500, 800, 2500, 5000];
    } else {
      return [100, 200, 1000, 5000];
    }
  }

  void getRefundNumbers() async {
    TrnsController controller = Get.find<TrnsController>();
    controller.isLoading = true;
    List<Future<Response>> actions = [
      controller.fetchRefundNumbers(),
      controller.fetchCurrentBalance(),
    ];
    List<Response> responses = await Future.wait(actions);
    Response response = responses[0];
    bool numberExists =
        response.body != null &&
        response.body?.containsKey('dsrNumber') &&
        response.body['dsrNumber'] != null &&
        response.body['dsrNumber'] != '';
    numberExists =
        numberExists ||
        (response.body != null &&
            response.body?.containsKey('distributorNumber') &&
            response.body['distributorNumber'] != null &&
            response.body['distributorNumber'] != '');
    if (numberExists) {
      isDsrSelected = false;
      if (response.body['dsrNumber'] != null &&
          response.body['dsrNumber'] != '') {
        isDsrSelected = true;
        dsrPhoneNumberController.text = response.body['dsrNumber'];
      }
      if (response.body['distributorNumber'] != null &&
          response.body['distributorNumber'] != '')
        destributorPhoneNumberController.text =
            response.body['distributorNumber'];
      if (responses[1].statusCode == 200) {
        controller.walletBalance = double.parse(
          double.parse(responses[1].body["currentBalance"]).toStringAsFixed(2),
        );
      } else {
        showMessageDialog(
          onClose: () => controller.backToHome(),
          isError: true,
          bodyContent: Text(
            'something_went_wrong'.tr,
            textAlign: TextAlign.center,
          ),
          footerContent: Text(
            'home'.tr,
            style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_LARGE,
              color: BtnTextColor,
            ),
          ),
          footerBgColor: ErrorColor,
          footerWidgetOnTap: () => controller.backToHome(),
        );
      }
    } else {
      showMessageDialog(
        onClose: () => controller.backToHome(),
        isError: true,
        bodyContent: Text('dso_error_text'.tr, textAlign: TextAlign.center),
        footerContent: Text(
          'home'.tr,
          style: TextStyle(
            fontSize: Dimensions.FONT_SIZE_LARGE,
            color: BtnTextColor,
          ),
        ),
        footerBgColor: ErrorColor,
        footerWidgetOnTap: () => controller.backToHome(),
      );
    }
    controller.isLoading = false;
    controller.update();
  }

  @override
  Widget build(BuildContext context) {
    List<int> amounts = getAmounts();
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<TrnsController>(
        initState: (_) {
          if (int.parse(Get.parameters['trnsType']!) !=
              TrnsType.B2BREFUND.index) {
            Get.find<TrnsController>().initializeAmountInputScreen();
          } else {
            getRefundNumbers();
          }
        },
        builder: (controller) {
          return Scaffold(
            bottomNavigationBar: BottomWidget(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    bottom: SizeConfig.screenHeight! * FooterTextPadding,
                  ),
                  child: controller.isNextLoading
                      ? Container(
                          child: Center(child: CircularProgressIndicator()),
                        )
                      : FooterButton(
                          title: 'next'.tr,
                          onPress: controller.amountTextController.text == ""
                              ? null
                              : () => gotoNextScreen(controller),
                        ),
                ),
              ],
            ),
            appBar: CustomAppBar(
              title: getTrnsAppBarTitle(
                transactionType: int.parse(Get.parameters['trnsType']!),
                overWriteTitle: controller.companyAppBarTitle(),
              ),
            ),
            body: controller.isLoading
                ? Container(child: Center(child: CircularProgressIndicator()))
                : Column(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            FocusScope.of(context).unfocus();
                            // SystemChannels.textInput.invokeMethod('TextInput.hide');
                          },
                          child: SingleChildScrollView(
                            child: Padding(
                              padding: EdgeInsets.only(
                                left: AppLeftPadding,
                                right: AppRightPadding,
                                top: 30,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  getHeaderInfo(
                                    payload: {
                                      'recipientNumber': controller
                                          .recipientPhoneNumberController
                                          .text,
                                    },
                                    controller: controller,
                                  ),
                                  SpaceVerticalMedium(),
                                  GestureDetector(
                                    onTap: () {
                                      FocusScope.of(
                                        context,
                                      ).requestFocus(amountFocusNode);
                                    },
                                    child: Container(
                                      height: 176,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: RadiusColor,
                                          width: 1,
                                        ),
                                        borderRadius: BorderRadiusSmall,
                                      ),
                                      child: Column(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Text(
                                                      "৳ ",
                                                      style: TextStyle(
                                                        fontSize: Dimensions
                                                            .FONT_SIZE_EXTRA_OVER_LARGE,
                                                      ),
                                                    ),
                                                    ConstrainedBox(
                                                      constraints: BoxConstraints(
                                                        minWidth: 10,
                                                        maxWidth:
                                                            SizeConfig
                                                                .screenWidth! -
                                                            120,
                                                      ),
                                                      child: IntrinsicWidth(
                                                        child: TextField(
                                                          // autofocus: true,
                                                          focusNode:
                                                              amountFocusNode,
                                                          maxLength: 40,
                                                          inputFormatters: [
                                                            FilteringTextInputFormatter.allow(
                                                              RegExp(r'[0-9]'),
                                                            ),
                                                          ],
                                                          controller: controller
                                                              .amountTextController,
                                                          style: TextStyle(
                                                            fontSize: Dimensions
                                                                .FONT_SIZE_EXTRA_OVER_LARGE,
                                                          ),
                                                          keyboardType:
                                                              TextInputType
                                                                  .number,
                                                          decoration: InputDecoration(
                                                            counterText: "",
                                                            prefixIconConstraints:
                                                                BoxConstraints(
                                                                  minWidth: 5,
                                                                  minHeight: 5,
                                                                ),
                                                            border: InputBorder
                                                                .none,
                                                            focusedBorder:
                                                                InputBorder
                                                                    .none,
                                                            enabledBorder:
                                                                InputBorder
                                                                    .none,
                                                            errorBorder:
                                                                InputBorder
                                                                    .none,
                                                            disabledBorder:
                                                                InputBorder
                                                                    .none,
                                                            contentPadding:
                                                                EdgeInsets.zero,
                                                            //hintText: "Amount",
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Text(
                                                  "current_balance".tr +
                                                      ": ৳${controller.walletBalance}",
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            height: 43,
                                            decoration: BoxDecoration(
                                              color: Green100,
                                              // border: Border.all(color: RadiusColor, width: 1),
                                              borderRadius: BorderRadius.only(
                                                bottomLeft: Radius.circular(8),
                                                bottomRight: Radius.circular(8),
                                              ),
                                            ),
                                            child: ListView(
                                              scrollDirection: Axis.horizontal,
                                              children: [
                                                ...List.generate(
                                                  4,
                                                  (index) => Row(
                                                    children: [
                                                      SpaceHorizontalMedium(),
                                                      GestureDetector(
                                                        onTap: () {
                                                          controller
                                                              .amountTextController
                                                              .text = amounts[index]
                                                              .toString();
                                                          controller.update();
                                                          shiftCursorToLeft(
                                                            controller
                                                                .amountTextController,
                                                          );
                                                        },
                                                        child: AmountTag(
                                                          amount:
                                                              amounts[index],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                SpaceHorizontalMedium(),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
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

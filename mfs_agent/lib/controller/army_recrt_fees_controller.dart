import 'package:agentapp/services/telemetry.dart';
// ignore_for_file: constant_pattern_never_matches_value_type

import 'dart:convert';
import 'dart:developer';

import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/models/army_recruitment_fees/get_bill/request/army_recrt_get_bill_data_request_model.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';

import '../data/repository/army_recrt_fees_repo.dart';
import '../helper/route_helper.dart';
import '../helper/ui_utils.dart';
import '../models/army_recruitment_fees/get_bill/request/army_recrt_get_bill_request_model.dart';
import '../models/army_recruitment_fees/get_bill/response/army_recrt_get_bill_data_response_model.dart';
import '../models/army_recruitment_fees/get_bill/response/army_recrt_get_bill_response_model.dart';
import '../models/army_recruitment_fees/list/army_recrt_circular_list_data_model.dart';
import '../models/army_recruitment_fees/list/army_recrt_circular_list_model.dart';
import '../models/army_recruitment_fees/payment/request/army_recrt_pay_bill_data_request_model.dart';
import '../models/army_recruitment_fees/payment/request/army_recrt_pay_bill_request_model.dart';
import '../models/army_recruitment_fees/payment/response/army_recrt_pay_bill_data_response_model.dart';
import '../models/army_recruitment_fees/payment/response/army_recrt_pay_bill_response_model.dart';
import '../models/fees_and_charges_model.dart';
import '../services/army_recrt_widget_service.dart';
import '../util/response_enum.dart';
import '../view/commonComponents/custom_dialog.dart';
import '../view/commonComponents/custom_snackbar.dart';

class ArmyRecrtFeesController extends GetxController {
  final ArmyRecrtFeesRepo armyRecrtFeesRepo;

  static ArmyRecrtFeesController get to => Get.find<ArmyRecrtFeesController>();

  ArmyRecrtFeesController({required this.armyRecrtFeesRepo});

  final ArmyRecrtWidgetService _widgetService = ArmyRecrtWidgetService();

  RxList<ArmyRecrtCircularListDataModel> armyRecrtFeesList =
      <ArmyRecrtCircularListDataModel>[].obs;
  ArmyRecrtCircularListModel? circularListModel;
  ArmyRecrtCircularListDataModel selectedArmyRecrtFees =
      ArmyRecrtCircularListDataModel();

  ArmyRecrtGetBillDataResponseModel? selectedBillDetails;

  GlobalKey<FormBuilderState> formKey = GlobalKey<FormBuilderState>();
  int selectedBillUserType = BillUserType.Self.index;

  RxBool isLoading = false.obs;
  RxBool isButtonLoading = false.obs;
  RxBool isPinValid = false.obs;

  FeesAndChargesModel? feesAndCharges;

  final TextEditingController searchController = TextEditingController(
    text: '',
  );

  final TextEditingController applicationCodeController = TextEditingController(
    text: '',
  );
  final FocusNode applicationCodeFocusNode = FocusNode();

  final TextEditingController notificationNumberController =
      TextEditingController(text: '');
  final FocusNode notificationNumberFocusNode = FocusNode();

  ArmyRecrtGetBillDataResponseModel? billDetails;
  ArmyRecrtPayBillResponseModel? payBillResponse;
  ArmyRecrtPayBillDataResponseModel? payBillDetails;

  @override
  void onInit() async {
    super.onInit();
    await getList();
  }

  @override
  void onClose() {
    super.onClose();
    isLoading.value = false;
    isButtonLoading.value = false;
    isPinValid.value = false;
  }

  bool checkFieldHasError({required String formControlName}) {
    final FormBuilderState? currentState = formKey.currentState;

    if (currentState != null &&
        currentState.fields.containsKey(formControlName)) {
      return currentState.fields[formControlName]?.hasError ?? false;
    }

    return false;
  }

  /// Filter Army Recruitment Fees List by search text
  void filterList() {
    String searchText = searchController.text.trim().toLowerCase();

    if (searchText.isEmpty) {
      // If search text is empty, reset the list
      armyRecrtFeesList.value = circularListModel?.data ?? [];
    } else {
      // Filter the list based on the search text
      armyRecrtFeesList.value = armyRecrtFeesList.where((
        ArmyRecrtCircularListDataModel item,
      ) {
        return item.circularName?.toLowerCase().contains(searchText) == true;
      }).toList();
    }
    update();
  }

  /// Fetch Army Recruitment Fees List
  Future<void> getList() async {
    try {
      isLoading.value = true;

      Response response = await armyRecrtFeesRepo.getList();

      if (response.statusCode == 200 &&
          response.body != null &&
          response.body["data"] != null) {
        circularListModel = ArmyRecrtCircularListModel.fromJson(response.body);
        armyRecrtFeesList.value = circularListModel?.data ?? [];
      } else if (response.statusCode != 406 && response.statusCode != 409) {
        showErrorDialogMessage(message: getResponseMessage(response));
      }
    } on Exception catch (e) {
      log("Error fetching Army Recruitment Fees List: $e");
      showErrorDialogMessage();
    } finally {
      isLoading.value = false;
    }
  }

  void clearInputScreenValues() {
    applicationCodeController.text = '';
    notificationNumberController.text = '';
    selectedBillUserType = BillUserType.Self.index;
    isButtonLoading.value = false;
  }

  void onCircularTap(int index) {
    FocusManager.instance.primaryFocus?.unfocus();
    selectedArmyRecrtFees = armyRecrtFeesList[index];

    Get.toNamed(RouteHelper.getArmyRecruitmentFeesInputScreenRoute());
  }

  void onApplicationCodeChange(String value) {
    applicationCodeController.value = TextEditingValue(
      text: value,
      selection: TextSelection(
        baseOffset: value.length,
        extentOffset: value.length,
      ),
    );

    if (formKey.currentState!.fields["applicationCode"]!.hasError) {
      formKey.currentState!.fields["applicationCode"]!.validate();
      update();
    }
  }

  void updateSelectedBillUserType(int value) {
    selectedBillUserType = value;
    notificationNumberController.text = '';
    update();
  }

  void onNotificationNumberChange(String value) {
    notificationNumberController.value = TextEditingValue(
      text: value,
      selection: TextSelection(
        baseOffset: value.length,
        extentOffset: value.length,
      ),
    );

    if (formKey.currentState!.fields["notificationNumber"]!.hasError) {
      formKey.currentState!.fields["notificationNumber"]!.validate();
      update();
    }
  }

  void onInputScreenNextTap() {
    FocusManager.instance.primaryFocus?.unfocus();

    if (formKey.currentState!.validate()) {
      formKey.currentState!.save();

      fetchBillDetails();
    }
  }

  Future<void> fetchBillDetails() async {
    try {
      isButtonLoading.value = true;

      ArmyRecrtGetBillRequestModel requestModel = ArmyRecrtGetBillRequestModel(
        data: ArmyRecrtGetBillDataRequestModel(
          applicationCode: applicationCodeController.text.trim(),
          channel: "Bank",
        ),
        processId: null,
      );

      Response response = await armyRecrtFeesRepo.fetchBill(requestModel);

      if (response.statusCode == 200 &&
          response.body != null &&
          response.body["data"] != null) {
        ArmyRecrtGetBillResponseModel responseModel =
            ArmyRecrtGetBillResponseModel.fromJson(response.body);

        final statusCode = StatusCode.parse(responseModel.statusCode!);

        switch (statusCode) {
          case StatusCode.success:
            log("Bill fetched successfully: ${responseModel.data}");
            billDetails = responseModel.data;

            Get.toNamed(RouteHelper.getArmyRecruitmentFeesConfigScreenRoute());
            break;

          case StatusCode.error:
            log("Error fetching bill: ${responseModel.message}");
            showErrorDialogMessage(message: getResponseMessage(response));
            break;
        }
        // Process the response and update UI accordingly
        log("Fetched Bill Details: ${response.body}");
        // You can navigate to a new screen or show a dialog with bill details
      } else if (response.statusCode != 406 && response.statusCode != 409) {
        showErrorDialogMessage(message: getResponseMessage(response));
      }
    } catch (e) {
      log("Error fetching bill details: $e");
      showErrorDialogMessage();
    } finally {
      isButtonLoading.value = false;
    }
  }

  Future<void> sufficientBalanceCheck() async {
    try {
      isButtonLoading.value = true;

      Response response = await armyRecrtFeesRepo.fetchFeesAndCharges(
        transactionType: "MODC",
        amount: billDetails!.amountToPay!,
      );

      if (response.statusCode == 200 && response.body != null) {
        feesAndCharges = FeesAndChargesModel.fromJson(response.body);

        if (feesAndCharges!.HasSufficientBalance!) {
          log("Fees and Charges fetched successfully.");

          Get.toNamed(RouteHelper.getArmyRecruitmentFeesSubmitScreenRoute());
        } else {
          showSnackBar(
            message: "insufficient_funds".tr,
            type: SnackbarType.Failed.index,
          );
        }
      } else if (response.statusCode != 406 && response.statusCode != 409) {
        log("Error fetching fees and charges");
        showErrorDialogMessage(message: getResponseMessage(response));
      }
    } catch (e) {
      showErrorDialogMessage();
    } finally {
      isButtonLoading.value = false;
    }
  }

  Future<void> payBill({required String pin}) async {
    Telemetry.paymentStart('ArmyRecruitmentFees');
    try {
      showProcessingDialog();

      ArmyRecrtPayBillRequestModel requestModel = ArmyRecrtPayBillRequestModel(
        data: ArmyRecrtPayBillDataRequestModel(
          applicationCode: applicationCodeController.text.trim(),
          pin: base64.encode(utf8.encode(pin)),
          trxRefNo: applicationCodeController.text.trim(),
          isCustomAmount: false,
          trxAmount: billDetails!.amountToPay!,
          serviceCharge: feesAndCharges!.ChargeAmount!,
          applicantPostId: billDetails!.applicantPostId!,
        ),
        notificationNo: notificationNumberController.text.trim(),
        processId: null,
      );

      Response response = await armyRecrtFeesRepo.payBill(requestModel);

      // Close the processing dialog
      if (Get.isDialogOpen!) {
        Get.back();
      }

      if (response.statusCode == 200 &&
          response.body != null &&
          response.body["data"] != null) {
        log("Payment successful: ${response.body}");

        payBillResponse = ArmyRecrtPayBillResponseModel.fromJson(response.body);

        final statusCode = StatusCode.parse(payBillResponse!.statusCode!);

        switch (statusCode) {
          case StatusCode.success:
            log("Payment successful: ${payBillResponse!.message}");
            payBillDetails = payBillResponse!.data;

            showSuccessDialog(
              bodyContent: _widgetService.successDialogBodyContent(
                controller: this,
                payload: payBillResponse!,
                descText:
                    "${billDetails!.circularName!} ${'payment_collected_successfully'.tr}",
              ),
              footerContent: _widgetService.successDialogFooterContent(),
              onClose: () => backToDashboard(),
              footerWidgetOnTap: () => backToDashboard(),
            );
            Telemetry.paymentResult(
              'ArmyRecruitmentFees',
              success: true,
              amount: billDetails!.amountToPay,
            );
            break;

          case StatusCode.error:
            Telemetry.paymentResult('ArmyRecruitmentFees', success: false);
            log("Error paying bill: ${payBillResponse!.message}");
            showErrorDialogMessage(message: getResponseMessage(response));
            break;
        }
      } else if (response.statusCode != 406 && response.statusCode != 409) {
        Telemetry.paymentResult('ArmyRecruitmentFees', success: false);
        showErrorDialogMessage(message: getResponseMessage(response));
      }
    } catch (e) {
      Telemetry.paymentResult('ArmyRecruitmentFees', success: false);
      log("Error paying bill: $e");
      showErrorDialogMessage();
    }
  }

  void backToDashboard() {
    Get.offAllNamed(RouteHelper.getDashboardRoute());
  }
}

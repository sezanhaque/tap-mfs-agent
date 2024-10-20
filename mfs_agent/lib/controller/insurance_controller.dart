import 'package:agentapp/controller/trns_controller.dart';
import 'package:agentapp/data/repository/insurance_repo.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/companyModel.dart';
import 'package:agentapp/models/dynamic_response_payload.dart';
import 'package:agentapp/models/insurance/insurance_Preview_Payment_Model.dart';
import 'package:agentapp/models/insurance/insurance_config_data_model.dart';
import 'package:agentapp/models/insurance/insurance_model.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InsuranceController extends GetxController {
  final InsuranceRepo insuranceRepo;
  final SharedPreferences sharedPreferences;

  InsuranceController(
      {required this.insuranceRepo, required this.sharedPreferences});

  var insuranceCompanyList = <InsuranceModel>[].obs;
  var filteredInsuranceCompany = <InsuranceModel>[].obs;
  var isLoading = false.obs;
  TextEditingController searchTextController = TextEditingController(text: "");

  TrnsController trnsController = Get.find<TrnsController>();

  late InsuranceModel selectedInsurance;

  List<InsuranceConfigDataModel> insuranceConfigData = [];

  /// _____ Dynamic Input: Start _____

  int selectedBillUserType = BillUserType.Self.index;

  /// Map to store field values
  Map<String, dynamic> dynamicInputFieldValues = {};

  /// Initialize field values based on fieldList
  void initializeFieldValues(List<FieldList> fieldList) {
    fieldList.forEach((field) {
      dynamicInputFieldValues[field.name] = '';
    });
  }

  /// Function to update field values
  void updateFieldValue(String fieldName, dynamic value) {
    dynamicInputFieldValues[fieldName] = value;
  }

  /// Function to get field value
  dynamic getFieldValue(String fieldName) {
    return dynamicInputFieldValues[fieldName];
  }

  List<FieldList> fieldList = [];

  /// _____ Dynamic Input: End _____

  /// _____ Preview Payment: Start _____

  late InsurancePreviewPaymentModel previewPaymentModel;

  /// _____ Preview Payment: End _____

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onClose() {
    trnsController.selectedCompany = null;
    trnsController.recipientPhoneNumberController.text = "";
    super.onClose();
  }

  /// Fetch insurance list
  Future<void> fetchInsuranceList() async {
    try {
      isLoading(true);
      Response response = await insuranceRepo.fetchInsuranceList();

      if (response.statusCode == 200) {
        List<InsuranceModel> _insuranceList = response.body != null
            ? List<InsuranceModel>.from(response.body
                .map((item) => InsuranceModel.fromJson(item))
                .toList())
            : [];

        insuranceCompanyList.clear();
        insuranceCompanyList.assignAll(_insuranceList);

        filteredInsuranceCompany.clear();
        filteredInsuranceCompany.addAll(insuranceCompanyList);
      } else {
        showErrorDialogMessage(message: getResponseMessage(response));
      }
    } catch (e) {
      print(e);
      showErrorDialogMessage();
    } finally {
      isLoading(false);
    }
  }

  /// Filter insurance list
  void filterInsuranceList() {
    String searchText = searchTextController.text.trim().toLowerCase();
    filteredInsuranceCompany.clear();

    if (searchText.isEmpty) {
      filteredInsuranceCompany.addAll(insuranceCompanyList);
    } else {
      filteredInsuranceCompany.value =
          insuranceCompanyList.where((InsuranceModel insurance) {
        return insurance.name!.toLowerCase().contains(searchText) ||
            insurance.code!.toLowerCase().contains(searchText);
      }).toList();
    }
  }

  /// Function to fetch Insurance Config Data
  Future<void> fetchInsuranceConfigData(InsuranceModel insurance) async {
    selectedInsurance = insurance;
    dynamicInputFieldValues = {};

    try {
      isLoading(true);
      Response response = await insuranceRepo.fetchInsuranceConfigData(
          insuranceId: insurance.id!);

      if (response.statusCode == 200 && response.body != null) {
        insuranceConfigData = List<InsuranceConfigDataModel>.from(response.body
            .map((item) => InsuranceConfigDataModel.fromJson(item))
            .toList());

        initializeFieldValues(fieldList);
      } else {
        showErrorDialogMessage(message: getResponseMessage(response));
      }
    } catch (e) {
      print(e);
      showErrorDialogMessage();
    } finally {
      isLoading(false);
    }
  }

  /// Update selected biller user type
  void updateSelectedBillUserType(value) {
    selectedBillUserType = value;
    update();
  }

  /// Fetch Insurance Preview Payment Data
  Future<void> fetchInsurancePreviewPaymentData() async {
    try {
      isLoading(true);
      Response response = await insuranceRepo.fetchInsurancePreviewPayment(
          code: selectedInsurance.code!, fields: dynamicInputFieldValues);

      if (response.statusCode == 200 && response.body != null) {
        previewPaymentModel =
            InsurancePreviewPaymentModel.fromJson(response.body);

        if (previewPaymentModel.response?.responseType!.toLowerCase() ==
            enumToString(value: ResponseType.success)) {
          print(previewPaymentModel);

          /// Here we are navigating from insuranceController to
          /// trnsController because everything else for the transaction is
          /// already worked on trnsController for all other transaction.
          ///
          /// So, we don't want to rewrite the same code again and again.
          /// As the Insurance payment is dynamic, we separated the
          /// dynamic part into insuranceController and insuranceRepo.

          trnsController.insurancePreviewPaymentModel = previewPaymentModel;

          trnsController.selectedCompany = new CompanyModel(
              code: selectedInsurance.code,
              description: selectedInsurance.name,
              iconSource: selectedInsurance.logo);

          trnsController.recipientPhoneNumberController.text =
              dynamicInputFieldValues["billNumber"];

          /// If user don't need to input custom bill amount
          /// then fetch the fees & charges for that bill amount.
          ///
          /// For flow 1, 2 where isCustomAmount is false
          ///
          /// For flow 3 isCustomAmount is true
          if (!trnsController.insurancePreviewPaymentModel!.isCustomAmount) {
            Response insuranceFee = await trnsController.fetchBillFeeCharge(
                code: selectedInsurance.code!);

            if (insuranceFee.statusCode == 200) {
              trnsController.insurancePreviewPaymentModel!.payload?.add(
                  new Payload(
                      key: "chargeAmount",
                      label: "Charge",
                      value: "৳ ${insuranceFee.body["chargeAmount"]}"));

              trnsController.insurancePreviewPaymentModel!.chargeAmount =
                  insuranceFee.body["chargeAmount"];

              previewPaymentModel.totalAmount =
                  double.parse(previewPaymentModel.billAmount!) +
                      double.parse(previewPaymentModel.chargeAmount!);

              Get.toNamed(RouteHelper.getTrnsInfoConfirmationScreen(
                  TrnsType.Insurance.index));
            } else {
              showSnackBar(
                  message: insuranceFee.body["message"],
                  type: SnackbarType.Failed.index);
            }
          }

          /// else go to Bill confirm screen
          /// For flow 3 where isCustomAmount is true
          else {
            Get.toNamed(RouteHelper.getTrnsInfoConfirmationScreen(
                TrnsType.Insurance.index));
          }
        } else if (previewPaymentModel.response?.responseType!.toLowerCase() ==
            enumToString(value: ResponseType.info)) {
          showMessageDialog(
              isDismissible: true,
              isError: false,
              bodyContent: Column(
                children: [
                  Text(
                    'bill_already_paid'.tr,
                    style: TextStyle(
                        fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                        color: PrimaryColor),
                  )
                ],
              ),
              bodyIcon: ImageConstants.BILL_PAY_SUCCESS,
              footerBgColor: PrimaryColor,
              footerContent: Text(
                'home'.tr,
                style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
              ),
              onClose: () => Get.offAllNamed(RouteHelper.getDashboardRoute()),
              footerWidgetOnTap: () =>
                  Get.offAllNamed(RouteHelper.getDashboardRoute()));
        } else if (previewPaymentModel.response?.responseType ==
            enumToString(value: ResponseType.error)) {
          showErrorDialogMessage(
              message: previewPaymentModel.getResponseMessage(),
              onClose: () {
                Get.back();
              },
              footerWidgetOnTap: () {
                Get.back();
              });
        }
      } else if (response.statusCode == 400 || response.statusCode == 404) {
        showErrorDialogMessage(
            message: getResponseMessage(response),
            onClose: () {
              Get.back();
            },
            footerWidgetOnTap: () {
              Get.back();
            });
      } else {
        showErrorDialogMessage(
            message: previewPaymentModel.getResponseMessage(),
            onClose: () {
              Get.back();
            },
            footerWidgetOnTap: () {
              Get.back();
            });
      }
    } catch (e) {
      print(e);
      showErrorDialogMessage();
    } finally {
      isLoading(false);
    }
  }
}

/// Show error dialog message
void showErrorDialogMessage(
    {String? message,
    bool isError = true,
    Function? footerWidgetOnTap,
    Function? onClose}) {
  showMessageDialog(
      isError: isError,
      isDismissible: true,
      onClose: onClose ??
          () {
            Get.back();
            Get.back();
          },
      bodyContent: Text(message ?? 'something_went_wrong'.tr,
          textAlign: TextAlign.center),
      footerContent: Text(
        'back'.tr,
        style: TextStyle(
            fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
      ),
      footerBgColor: ErrorColor,
      footerWidgetOnTap: footerWidgetOnTap ??
          () {
            Get.back();
            Get.back();
          });
}

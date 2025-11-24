import 'package:agentapp/controller/trns_controller.dart';
import 'package:agentapp/data/repository/institute_repo.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/institute/institute_preview_payment_model.dart';
import 'package:agentapp/models/company_model.dart';
import 'package:agentapp/models/dynamic_response_payload.dart';
import 'package:agentapp/models/institute/institute_config_data_model.dart';
import 'package:agentapp/models/institute/institute_model.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Institute Controller for Dynamic Institution Transaction.
///
/// In this app, every transaction is maintained from "trnsController".
///
/// But we are splitting few steps for Dynamic Institution Transaction from "trnsController":
/// * Fetch Institution List.
/// * Fetch Institution Config Data.
/// * Fetch Institution Preview Payment Data (This data will be transferred to "trnsController").
///
/// After fetching Preview Payment Data we will again use "trnsController" for remaining tasks.
///
/// Currently we are doing this because everything else is already written in "trnsController".
///
/// So we are reusing the same flow again and again.
class InstituteController extends GetxController {
  final InstituteRepo instituteRepo;
  final SharedPreferences sharedPreferences;

  InstituteController({
    required this.instituteRepo,
    required this.sharedPreferences,
  });

  /// Get the instance of the controller from anywhere in the app.
  static InstituteController get instance => Get.find<InstituteController>();

  var institutes = <InstituteModel>[].obs;
  var filteredInstitutes = <InstituteModel>[].obs;
  var isLoading = false.obs;
  TextEditingController searchTextController = TextEditingController(text: "");

  TrnsController trnsController = Get.find<TrnsController>();

  late InstituteModel selectedInstitute;

  /// For a institute, there will be multiple services.
  /// So, we need to select a service for which we want to make a transaction.
  late String? selectedServiceCode;

  List<InstituteConfigDataModel> instituteConfigDataModel = [];

  /// _____ Dynamic Input: Start _____

  int selectedBillUserType = BillUserType.Self.index;

  /// Map to store field values
  Map<String, dynamic> dynamicInputFieldValues = {};

  /// Initialize field values based on fieldList
  void initializeFieldValues(List<FieldList> fieldList) {
    for (var field in fieldList) {
      dynamicInputFieldValues[field.name] = '';
    }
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

  late InstitutePreviewPaymentModel institutePreviewPaymentModel;

  /// _____ Preview Payment: End _____

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onClose() {
    trnsController.institutePreviewPaymentModel = null;
    trnsController.selectedCompany = null;
    trnsController.recipientPhoneNumberController.text = "";

    super.onClose();
  }

  /// Function to fetch Institution List.
  Future<void> fetchInstitutes() async {
    try {
      isLoading(true);
      Response response = await instituteRepo.getInstitutionList();

      if (response.statusCode == 200) {
        List<InstituteModel> instituteList = response.body != null
            ? List<InstituteModel>.from(
                response.body.map((e) => InstituteModel.fromJson(e)).toList(),
              )
            : [];

        institutes.assignAll(instituteList);
        filteredInstitutes.assignAll(instituteList);
      } else {
        showErrorDialogMessage(message: getResponseMessage(response));
      }
    } catch (e) {
      showErrorDialogMessage();
    } finally {
      isLoading(false);
    }
  }

  /// Function to filter Institute list.
  void filterInstitutes(String query) {
    var lowerCaseQuery = query.toLowerCase();
    filteredInstitutes.value = institutes.where((institute) {
      return institute.name!.toLowerCase().contains(lowerCaseQuery) ||
          institute.code!.toLowerCase().contains(lowerCaseQuery);
    }).toList();
  }

  /// Function to fetch Institution Config Data.
  Future<void> fetchInstitutionConfigData(InstituteModel institute) async {
    selectedInstitute = institute;
    dynamicInputFieldValues = {};

    try {
      isLoading(true);
      Response response = await instituteRepo.fetchInstitutionConfigData(
        instituteId: institute.id!,
      );

      if (response.statusCode == 200) {
        List<InstituteConfigDataModel> configDataList = response.body != null
            ? List<InstituteConfigDataModel>.from(
                response.body
                    .map((e) => InstituteConfigDataModel.fromJson(e))
                    .toList(),
              )
            : [];

        instituteConfigDataModel.assignAll(configDataList);

        /// Here we are checking if there is only one service for the institution.
        /// If yes, then we will navigate to dynamic input screen.
        /// If no, then we will navigate to config data screen.
        if (configDataList.length == 1) {
          Get.toNamed(
            RouteHelper.getTrnsInstituteDynamicInputScreen(),
            arguments: [
              {"fieldList": configDataList.first.fieldList},
            ],
          );
        } else {
          Get.toNamed(RouteHelper.getTrnsInstituteConfigDataScreen());
        }
      } else {
        showErrorDialogMessage(message: getResponseMessage(response));
      }
    } catch (e) {
      showErrorDialogMessage();
    } finally {
      isLoading(false);
    }
  }

  /// Update selected biller user type
  void updateSelectedBillUserType(int value) {
    selectedBillUserType = value;
    update();
  }

  /// Get Institution Preview Payment Information.
  Future<void> fetchInstitutionPreviewPayment() async {
    try {
      isLoading(true);

      /// Checking if selected biller type is self
      /// then update the notification number as current user phone number
      if (selectedBillUserType == BillUserType.Self.index) {
        dynamicInputFieldValues['notificationNumber'] = sharedPreferences
            .getString(AppConstants.USER_MOBILE_NUMBER);
      }

      Response response = await instituteRepo.fetchInstitutionPreviewPayment(
        code: selectedServiceCode!,
        fields: dynamicInputFieldValues,
      );

      if (response.statusCode == 200) {
        institutePreviewPaymentModel = InstitutePreviewPaymentModel.fromJson(
          response.body,
        );

        if (institutePreviewPaymentModel.response?.responseType!
                .toLowerCase() ==
            enumToString(value: ResponseType.success)) {
          print(institutePreviewPaymentModel);

          // Get.toNamed(RouteHelper.getTrnsInstituteConfirmScreen());

          /// Here we are navigating from instituteController to
          /// trnsController because everything else for the transaction is
          /// already worked on trnsController for all other transaction.
          ///
          /// So, we don't want to rewrite the same code again and again.
          /// As the Institute payment is dynamic, we separated the
          /// dynamic part into instituteController and instituteRepo.

          trnsController.institutePreviewPaymentModel =
              institutePreviewPaymentModel;

          trnsController.selectedCompany = CompanyModel(
            code: selectedInstitute.code,
            description: selectedInstitute.name,
            iconSource: selectedInstitute.logo,
          );

          trnsController.recipientPhoneNumberController.text =
              dynamicInputFieldValues["billNumber"];

          /// If user don't need to input custom bill amount
          /// then fetch the fees & charges for that bill amount.
          ///
          /// For flow 1, 2 where isCustomAmount is false
          ///
          /// For flow 3 isCustomAmount is true
          if (!trnsController.institutePreviewPaymentModel!.isCustomAmount) {
            Response instituteFee = await trnsController.fetchInstituteFee(
              code: selectedInstitute.code!,
            );

            if (instituteFee.statusCode == 200) {
              trnsController.institutePreviewPaymentModel!.payload?.add(
                Payload(
                  key: "chargeAmount",
                  label: "Charge",
                  value: "৳ ${instituteFee.body["chargeAmount"]}",
                ),
              );

              trnsController.institutePreviewPaymentModel!.chargeAmount =
                  instituteFee.body["chargeAmount"];

              institutePreviewPaymentModel.totalAmount =
                  double.parse(institutePreviewPaymentModel.billAmount!) +
                  double.parse(institutePreviewPaymentModel.chargeAmount!);

              Get.toNamed(
                RouteHelper.getTrnsInfoConfirmationScreen(
                  TrnsType.Institution.index,
                ),
              );
            } else {
              showSnackBar(
                message: instituteFee.body["message"],
                type: SnackbarType.Failed.index,
              );
            }
          }
          /// else go to Bill confirm screen
          /// For flow 3 where isCustomAmount is true
          else {
            Get.toNamed(
              RouteHelper.getTrnsInfoConfirmationScreen(
                TrnsType.Institution.index,
              ),
            );
          }
        } else if (institutePreviewPaymentModel.response?.responseType!
                .toLowerCase() ==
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
                    color: PrimaryColor,
                  ),
                ),
              ],
            ),
            bodyIcon: ImageConstants.BILL_PAY_SUCCESS,
            footerBgColor: PrimaryColor,
            footerContent: Text(
              'home'.tr,
              style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_LARGE,
                color: BtnTextColor,
              ),
            ),
            onClose: () => Get.offAllNamed(RouteHelper.getDashboardRoute()),
            footerWidgetOnTap: () =>
                Get.offAllNamed(RouteHelper.getDashboardRoute()),
          );
        } else if (institutePreviewPaymentModel.response?.responseType ==
            enumToString(value: ResponseType.error)) {
          showErrorDialogMessage(
            message: institutePreviewPaymentModel.getResponseMessage(),
            onClose: () {
              Get.back();
            },
            footerWidgetOnTap: () {
              Get.back();
            },
          );
        }
      } else if (response.statusCode == 400 || response.statusCode == 404) {
        showErrorDialogMessage(
          message: getResponseMessage(response),
          onClose: () {
            Get.back();
          },
          footerWidgetOnTap: () {
            Get.back();
          },
        );
      } else {
        showErrorDialogMessage(
          message: institutePreviewPaymentModel.getResponseMessage(),
          onClose: () {
            Get.back();
          },
          footerWidgetOnTap: () {
            Get.back();
          },
        );
      }
    } catch (e) {
      showErrorDialogMessage(
        onClose: () {
          Get.back();
        },
        footerWidgetOnTap: () {
          Get.back();
        },
      );
    } finally {
      isLoading(false);
    }
  }

  /// Show error dialog message
  void showErrorDialogMessage({
    String? message,
    bool isError = true,
    Function? footerWidgetOnTap,
    Function? onClose,
  }) {
    showMessageDialog(
      isError: isError,
      isDismissible: true,
      onClose:
          onClose ??
          () {
            Get.back();
            Get.back();
          },
      bodyContent: Text(
        message ?? 'something_went_wrong'.tr,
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
      footerWidgetOnTap:
          footerWidgetOnTap ??
          () {
            Get.back();
            Get.back();
          },
    );
  }
}

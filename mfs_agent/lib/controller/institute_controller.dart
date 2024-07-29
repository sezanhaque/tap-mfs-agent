import 'dart:convert';
import 'package:agentapp/data/repository/institute_repo.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/models/institute_config_data_model.dart';
import 'package:agentapp/models/institute_model.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:agentapp/util/app_util.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InstituteController extends GetxController implements GetxService {
  final InstituteRepo instituteRepo;
  final SharedPreferences sharedPreferences;

  InstituteController(
      {@required this.instituteRepo, @required this.sharedPreferences});

  var institutes = <InstituteModel>[].obs;
  var filteredInstitutes = <InstituteModel>[].obs;
  var isLoading = false.obs;
  TextEditingController searchTextController = TextEditingController(text: "");

  InstituteModel selectedInstitute = new InstituteModel();

  var instituteConfigDataModel = <InstituteConfigDataModel>[].obs;
  // List<InstituteConfigDataModel> instituteConfigDataModel = [];

  // InstitutePreviewPaymentModel institutePreviewPaymentModel;
  // InstitutePaymentSummaryModel institutePaymentSummaryModel;
  // List<InstituteModel> listOfInstitute = [];

  /// _____ Dynamic Input: Start _____
  GlobalKey<FormBuilderState> formBuilderKey = GlobalKey<FormBuilderState>();
  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController billNumberController = TextEditingController();
  TextEditingController recipientPhoneNumberController =
      new TextEditingController(text: "");
  int selectedBillUserType = BillUserType.Self.index;

  /// Map to store field values
  var dynamicInputFieldValues = <String, dynamic>{}.obs;

  Map<String, String> selectedValues = {};

  /// Initialize field values based on fieldList
  void initializeFieldValues(List<FieldList> fieldList) {
    for (var field in fieldList) {
      // Initialize with an empty string
      // if (!dynamicInputFieldValues?.keys?.contains(field.name)) {
      //   // dynamicInputFieldValues[field.name] = '';
      //   dynamicInputFieldValues.putIfAbsent(field.name, () => "");
      // }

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

  bool checkFieldHasError(formControlName) {
    if (formBuilderKey.currentState != null &&
        formBuilderKey.currentState.fields != null &&
        formBuilderKey.currentState.fields.containsKey(formControlName)) {
      return formBuilderKey?.currentState?.fields[formControlName]?.hasError;
    }
    print('here');
    return false;
  }

  /// _____ Dynamic Input: End _____

  @override
  void onInit() {
    super.onInit();
  }

  /// Reset the values of Institute controller.
  void resetValues() {
    // institutes = <InstituteModel>[].obs;
    // filteredInstitutes = <InstituteModel>[].obs;
    searchTextController.text = "";
    // selectedInstitute = null;

    // instituteConfigDataModel = <InstituteConfigDataModel>[].obs;

    // dynamicInputFieldValues = null;
    // recipientPhoneNumberController.text = "";
    // billNumberController.text = "";
    // selectedBillUserType = BillUserType.Self.index;
  }

  /// Function to fetch Institution List.
  Future<void> fetchInstitutes() async {
    try {
      isLoading(true);
      Response response = await instituteRepo.getInstitutionList();

      if (response.statusCode == 200) {
        List<InstituteModel> instituteList = response.body != null
            ? List<InstituteModel>.from(
                response.body.map((e) => InstituteModel.fromJson(e)).toList())
            : [];

        institutes.assignAll(instituteList);
        filteredInstitutes.assignAll(instituteList);
      } else {
        showMessageDialog(
            isError: true,
            isDismissible: true,
            onClose: () {
              Get.back();
              Get.back();
            },
            bodyContent:
                Text(getResponseMessage(response), textAlign: TextAlign.center),
            footerContent: Text(
              'back'.tr,
              style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
            ),
            footerBgColor: ErrorColor,
            footerWidgetOnTap: () {
              Get.back();
              Get.back();
            });
      }
    } catch (e) {
      showMessageDialog(
          isError: true,
          isDismissible: true,
          onClose: () {},
          bodyContent:
              Text("something_went_wrong".tr, textAlign: TextAlign.center),
          footerContent: Text(
            'back'.tr,
            style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
          ),
          footerBgColor: ErrorColor,
          footerWidgetOnTap: () {
            Get.back();
            Get.back();
          });
    } finally {
      isLoading(false);
    }
  }

  /// Function to filter Institute list.
  void filterInstitutes(String query) {
    var lowerCaseQuery = query.toLowerCase();
    filteredInstitutes.value = institutes.where((institute) {
      return institute.name.toLowerCase().contains(lowerCaseQuery) ||
          institute.code.toLowerCase().contains(lowerCaseQuery);
    }).toList();
  }

  void getInstitutionConfigData(InstituteModel institute) {
    selectedInstitute = institute;
  }

  /// Function to fetch Institution List.
  Future<void> fetchInstitutionConfigData(InstituteModel institute) async {
    selectedInstitute = institute;

    try {
      isLoading(true);
      Response response = await instituteRepo.fetchInstitutionConfigData(
          instituteId: institute.id);

      if (response.statusCode == 200) {
        List<InstituteConfigDataModel> configDataList = response.body != null
            ? List<InstituteConfigDataModel>.from(response.body
                .map((e) => InstituteConfigDataModel.fromJson(e))
                .toList())
            : [];

        instituteConfigDataModel.assignAll(configDataList);
      } else {
        showMessageDialog(
            isError: true,
            isDismissible: true,
            onClose: () {
              Get.back();
              Get.back();
            },
            bodyContent:
                Text(getResponseMessage(response), textAlign: TextAlign.center),
            footerContent: Text(
              'back'.tr,
              style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
            ),
            footerBgColor: ErrorColor,
            footerWidgetOnTap: () {
              Get.back();
              Get.back();
            });
      }
    } catch (e) {
      showMessageDialog(
          isError: true,
          isDismissible: true,
          onClose: () {},
          bodyContent:
              Text("something_went_wrong".tr, textAlign: TextAlign.center),
          footerContent: Text(
            'back'.tr,
            style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
          ),
          footerBgColor: ErrorColor,
          footerWidgetOnTap: () {
            Get.back();
            Get.back();
          });
    } finally {
      isLoading(false);
    }
  }

  // bool checkFieldHasError(formControlName) {
  //   if (formKey.currentState != null &&
  //       formKey.currentState.fields != null &&
  //       formKey.currentState.fields.containsKey(formControlName)) {
  //     return formKey?.currentState?.fields[formControlName]?.hasError;
  //   }
  //   print('here');
  //   return false;
  // }

  void updateSelectedBillUserType(value) {
    selectedBillUserType = value;
    if (selectedBillUserType != BillUserType.Self.index) {
      recipientPhoneNumberController.text = "";
    }
    update();
  }
}

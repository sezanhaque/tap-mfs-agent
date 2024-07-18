import 'dart:convert';
import 'package:agentapp/data/repository/institute_repo.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/models/institute_model.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:agentapp/util/app_util.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InstituteController extends GetxController implements GetxService {
  final InstituteRepo instituteRepo;
  final SharedPreferences sharedPreferences;

  InstituteController(
      {@required this.instituteRepo, @required this.sharedPreferences});

  var institutes = <InstituteModel>[].obs;
  var filteredInstitutes = <InstituteModel>[].obs;
  var isLoading = true.obs;

  InstituteModel selectedInstitute;

  TextEditingController searchTextController = TextEditingController(text: "");

  // InstitutePreviewPaymentModel institutePreviewPaymentModel;
  // InstitutePaymentSummaryModel institutePaymentSummaryModel;
  // List<InstituteModel> listOfInstitute = [];

  @override
  void onInit() {
    super.onInit();
    // fetchInstitutes();
  }

  /// Reset the values of Institute controller.
  void resetValues() {
    institutes = <InstituteModel>[].obs;
    filteredInstitutes = <InstituteModel>[].obs;
    searchTextController.text = "";
    selectedInstitute = null;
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

  /// Function to fetch Institution List.
  Future<void> fetchInstitutionConfigData() async {
    try {
      isLoading(true);
      Response response = await instituteRepo.fetchInstitutionConfigData(
          instituteId: selectedInstitute.id);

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
}

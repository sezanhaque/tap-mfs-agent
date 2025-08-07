import 'dart:developer';

import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data/repository/army_recrt_fees_repo.dart';
import '../models/army_recruitment_fees/circular_list_data_model.dart';
import '../models/army_recruitment_fees/circular_list_model.dart';
import '../models/fees_and_charges_model.dart';
import '../view/commonComponents/custom_dialog.dart';

class ArmyRecrtFeesController extends GetxController {
  final ArmyRecrtFeesRepo armyRecrtFeesRepo;

  static ArmyRecrtFeesController get to => Get.find<ArmyRecrtFeesController>();

  ArmyRecrtFeesController({required this.armyRecrtFeesRepo});

  CircularListModel? circularListModel;
  //  = CircularListModel(
  //   statusCode: 200,
  //   message: "Success",
  //   trxRefNo: null,
  //   data: [
  //     CircularListDataModel(
  //         circularName: "MODC Sainik Recruitment 2025",
  //         circularDetails: "234.234.Govt.201.Agriculture Mins",
  //         circularId: 1,
  //         circularDocUrl: null,
  //         circularDocName: "circular_modc",
  //         logo:
  //             "https://upload.wikimedia.org/wikipedia/commons/thumb/7/73/Seal_of_Ministry_of_Defence_Constabulary_%28MODC%29.svg/900px-Seal_of_Ministry_of_Defence_Constabulary_%28MODC%29.svg.png?20240204150445",
  //         isActive: true),
  //   ],
  // );

  RxList<CircularListDataModel> armyRecrtFeesList =
      <CircularListDataModel>[].obs;

  int selectedBillUserType = BillUserType.Self.index;
  Map<String, dynamic> dynamicInputFieldValues = {};
  RxDouble walletBalance = 0.0.obs;
  RxBool isLoading = false.obs;
  RxBool isButtonLoading = false.obs;
  FeesAndChargesModel? feesAndCharges;
  RxBool isPinValid = false.obs;
  final TextEditingController searchController = TextEditingController();

  @override
  void onInit() async {
    super.onInit();
    // Initialize the controller and fetch the initial data
    await fetchArmyRecrtFeesList();
  }

  @override
  void onClose() {
    super.onClose();
    dynamicInputFieldValues.clear();
    isLoading.value = false;
    isButtonLoading.value = false;
    isPinValid.value = false;
  }

  /// Filter Army Recruitment Fees List by search text
  void filterList() {
    String searchText = searchController.text.trim().toLowerCase();

    if (searchText.isEmpty) {
      // If search text is empty, reset the list
      armyRecrtFeesList.value = circularListModel?.data ?? [];
    } else {
      // Filter the list based on the search text
      armyRecrtFeesList.value =
          armyRecrtFeesList.where((CircularListDataModel item) {
        return item.circularName?.toLowerCase().contains(searchText) == true;
      }).toList();
    }
    update(); // Update the UI
  }

  /// Fetch Army Recruitment Fees List
  Future<void> fetchArmyRecrtFeesList() async {
    try {
      isLoading.value = true;

      Response response = await armyRecrtFeesRepo.fetchArmyRecrtFeesList();

      if (response.statusCode == 200 &&
          response.body != null &&
          response.body["data"] != null) {
        circularListModel = CircularListModel.fromJson(response.body);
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
}

import 'package:agentapp/models/army_recruitment_fees/army_recrt_fees_payload_model.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data/repository/army_recrt_fees_repo.dart';
import '../models/fees_and_charges_model.dart';

class ArmyRecrtFeesController extends GetxController {
  final ArmyRecrtFeesRepo armyRecrtFeesRepo;

  static ArmyRecrtFeesController get to => Get.find<ArmyRecrtFeesController>();

  ArmyRecrtFeesController({required this.armyRecrtFeesRepo});

  RxList<ArmyRecrtFeesPayloadModel> armyRecrtFeesList =
      <ArmyRecrtFeesPayloadModel>[].obs;

  int selectedBillUserType = BillUserType.Self.index;
  Map<String, dynamic> dynamicInputFieldValues = {};
  RxDouble walletBalance = 0.0.obs;
  RxBool isLoading = false.obs;
  RxBool isButtonLoading = false.obs;
  FeesAndChargesModel? feesAndCharges;
  RxBool isPinValid = false.obs;
  final TextEditingController searchController = TextEditingController();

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
      armyRecrtFeesList.value = armyRecrtFeesList;
    } else {
      // Filter the list based on the search text
      armyRecrtFeesList.value = armyRecrtFeesList.where((item) {
        return item.name.toLowerCase().contains(searchText) ||
            item.id.toString().contains(searchText);
      }).toList();
    }
    update(); // Update the UI
  }
}

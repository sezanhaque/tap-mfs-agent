import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/data/model/response/response_model.dart';
import 'package:mfs_agent/data/repository/home_repo.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/view/commonComponents/custom_snackbar.dart';

class HomeController extends GetxController implements GetxService {
  final HomeRepo homeRepo;

  HomeController({@required this.homeRepo});

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  var availableBalance = "".obs;
  var showBalance = false.obs;

  Future<ResponseModel> checkBalance() async {
    _isLoading = true;
    update();
    Response response = await homeRepo.balanceCheck();
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      availableBalance.value = response.body["currentBalance"];

      responseModel = ResponseModel(true, 'successful');
    } else {
      responseModel = ResponseModel(false, response.statusText);
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  Future<void> viewBalance() async {
    if (!showBalance.value) {
      Response response = await homeRepo.balanceCheck();
      if (response.statusCode == 200) {
        availableBalance.value = response.body["currentBalance"];
        showBalance.value = !showBalance.value;
        Future.delayed(const Duration(milliseconds: 5000), () {
          showBalance.value = !showBalance.value;
        });
      }
      // else {
      //   showBalance.value = false;
      //   showSnackBar(
      //       title: "no_internet".tr,
      //       message: "no_internet_message".tr,
      //       type: SnackbarType.Warning.index,
      //       position: SnackPosition.TOP);
      // }
    }
  }

  String getUserPhoneNumber() {
    return homeRepo.getUserMobile();
  }

  String getUserName() {
    return homeRepo.getUserName();
  }
}
